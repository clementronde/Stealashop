--!nocheck
-- map035 : REMET LES SALLES DE LA ZONE 1 (STORE_Z1_Superette, STORE_Z1_Kiosque) COMME AVANT MAP-030 (refus de Clement du 10/12 : « elle etait bien, fallait juste
-- retirer des etageres » ; « trop de brightness »). Ordre inverse des scripts :
--   5. map034 (essai toit)       : detruit la piece Map034_Occulteur si elle a ete posee ;
--   4. zone4_20 partie B         : efface Z420_OrigB / Z420_OrigC (la vraie origine est plus loin, Map030b_Orig) ;
--   3. zone156_07                : detruit les Attachment Map030c_Lumiere_* (et leur PointLight), poses par ce script ;
--   2. map030b                   : remet chaque PointLight des CeilingLight* a Map030b_Orig (« Enabled;couleur;Brightness;Range ») ;
--   1. map030 v1 a v4            : remet Color (et UsePartColor) des pieces et Decal/Texture portant Map030_OrigColor, detruit les nappes Map030 (Nappe_Sol_M030...).
-- GARDE : les etageres de map029 (4 rangees, allee centrale), l'Ambient #B8A898 choisi par Clement, tout ce qui est hors des 2 magasins de la zone 1.
-- Releve du 10/12 (lecture seule) : Ceiling (origine blanc #FFFFFF), InnerWall_L/R/B (Superette #F7F7F2, Kiosque #F4EFE6), 8 PointLight de CeilingLight
-- (Superette allumees 0,35 / 30 ; Kiosque ETEINTES a l'origine, 0,6 / 40), 12 Attachment Map030c, 2 Nappe_Sol_M030.
-- MODE unique (restauration) ; DRY_RUN = true d'abord : liste piece par piece avant -> apres, compte ce qui revient a l'origine.
-- Une ligne « ! » par valeur d'origine introuvable. Edit seulement, place DEV. Aucun Script, aucune lumiere neuve, rien dans Lighting.

local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CH = game:GetService("ChangeHistoryService")
local z1 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_1")
if not z1 then note("! Map/Zone_1 absent"); return fin() end
local rec = (not DRY_RUN) and CH:TryBeginRecording("map035 restaurer z1") or nil

local nbad, c = 0, { occ = 0, z420 = 0, att = 0, lum = 0, coul = 0, nappe = 0 }
local function bad(s) nbad += 1; note("! " .. s) end
local function court(i, st) return st.Name:sub(10) .. " " .. i:GetFullName():sub(#st:GetFullName() + 2) end

for _, nom in { "STORE_Z1_Superette", "STORE_Z1_Kiosque" } do
	local st = z1:FindFirstChild(nom)
	if not st then bad(nom .. " absent"); continue end
	note("== " .. nom)

	-- 5. map034
	for _, d in st:GetDescendants() do
		if d.Name == "Map034_Occulteur" and d:IsA("BasePart") then
			c.occ += 1; note("  map034 : " .. court(d, st) .. " detruit")
			if not DRY_RUN then d:Destroy() end
		end
	end

	-- 3. zone156_07 : Attachment Map030c_Lumiere_* (avant 4, pour ne pas compter leurs PointLight)
	for _, d in st:GetDescendants() do
		if d:IsA("Attachment") and d.Name:match("^Map030c_Lumiere_") then
			c.att += 1; note("  zone156_07 : " .. court(d, st) .. " (et sa PointLight) detruit")
			if not DRY_RUN then d:Destroy() end
		end
	end

	for _, d in st:GetDescendants() do
		if d:IsA("Attachment") and d.Name:match("^Map030c_Lumiere_") then continue end -- deja comptes (a sec)
		if d.Parent and d.Parent:IsA("Attachment") and d.Parent.Name:match("^Map030c_Lumiere_") then continue end

		-- 4. zone4_20 B
		if d:GetAttribute("Z420_OrigB") ~= nil or d:GetAttribute("Z420_OrigC") ~= nil then
			c.z420 += 1
			if not DRY_RUN then d:SetAttribute("Z420_OrigB", nil); d:SetAttribute("Z420_OrigC", nil) end
			if d:GetAttribute("Map030b_Orig") == nil then bad(court(d, st) .. " : Z420 sans Map030b_Orig, origine d'avant map030b introuvable") end
		end

		-- 2. map030b
		local o = d:GetAttribute("Map030b_Orig")
		if o ~= nil then
			local en, hex, b, r = string.match(tostring(o), "^(%a+);(%x+);([%d%.]+);([%d%.]+)$")
			if not (en and d:IsA("Light")) then bad(court(d, st) .. " : Map030b_Orig illisible (" .. tostring(o) .. ")")
			else
				c.lum += 1
				note(("  map030b : %s : %s B %.2f #%s R %.0f -> %s B %.2f #%s R %.0f"):format(court(d, st), tostring(d.Enabled), d.Brightness, d.Color:ToHex(), d.Range, en, tonumber(b), hex, tonumber(r)))
				if not DRY_RUN then
					d.Enabled = (en == "true"); d.Color = Color3.fromHex(hex); d.Brightness = tonumber(b); d.Range = tonumber(r)
					d:SetAttribute("Map030b_Orig", nil)
				end
			end
		elseif d:IsA("Light") and d.Parent and d.Parent.Name:match("^CeilingLight") then
			bad(court(d, st) .. " : PointLight de CeilingLight sans Map030b_Orig (origine introuvable)")
		end

		-- 1. map030 : nappes, puis couleurs
		if d:GetAttribute("Map030") == true and d:IsA("BasePart") then
			c.nappe += 1; note("  map030 : " .. court(d, st) .. " (nappe) detruite")
			if not DRY_RUN then d:Destroy() end
			continue
		end
		local oc = d:GetAttribute("Map030_OrigColor")
		if oc ~= nil then
			if typeof(oc) ~= "Color3" then bad(court(d, st) .. " : Map030_OrigColor illisible")
			elseif d:IsA("BasePart") then
				c.coul += 1
				note(("  map030 : %s : #%s -> #%s"):format(court(d, st), d.Color:ToHex(), oc:ToHex()))
				if not DRY_RUN then
					d.Color = oc; d:SetAttribute("Map030_OrigColor", nil)
					if d:GetAttribute("Map030_OrigUPC") == false then d.UsePartColor = false; d:SetAttribute("Map030_OrigUPC", nil) end
				end
			elseif d:IsA("Decal") then
				c.coul += 1
				note(("  map030 : %s (%s) : #%s -> #%s"):format(court(d, st), d.ClassName, d.Color3:ToHex(), oc:ToHex()))
				if not DRY_RUN then d.Color3 = oc; d:SetAttribute("Map030_OrigColor", nil) end
			end
		end
	end

	-- controle apres ecriture : plus aucune trace des 5 scripts dans le magasin
	if not DRY_RUN then
		local reste = {}
		for _, d in st:GetDescendants() do
			for _, k in { "Map030_OrigColor", "Map030_OrigUPC", "Map030b_Orig", "Z420_OrigB", "Z420_OrigC", "Map030" } do
				if d:GetAttribute(k) ~= nil then reste[#reste + 1] = court(d, st) .. "/" .. k end
			end
			if d.Name:match("^Map030c_") or d.Name == "Map034_Occulteur" or d.Name:match("_M030$") then reste[#reste + 1] = court(d, st) end
		end
		if #reste > 0 then bad(nom .. " : traces restantes : " .. table.concat(reste, ", ", 1, math.min(#reste, 10))) end
	end
end
if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end

note(("BILAN%s : %d couleur(s) remise(s) a l'origine (map030), %d nappe(s) detruite(s), %d PointLight remise(s) a l'origine (map030b), %d Attachment Map030c detruit(s), %d trace(s) Z420 effacee(s), %d occulteur(s) map034 detruit(s) ; %d probleme(s)."):format(
	DRY_RUN and " A SEC (rien n'a change)" or " ECRIT", c.coul, c.nappe, c.lum, c.att, c.z420, c.occ, nbad))
note("Attendu (releve du 10/12) : 8 couleurs (2 Ceiling, 6 InnerWall), 2 nappes, 8 PointLight, 12 Attachment, 8 traces Z420 (celles des Map030c partent avec eux), 0 ou 2 occulteurs.")
return fin()

--!nocheck
-- zone156_08 : CORRECTIF CIBLE par nom (pieces trouvees par rayons en lecture seule depuis la camera de z6_olympus_v4, DEV v2145, le 10/12).
--   OLYMPUS : les « flancs gris-bleu granuleux » vus de la rue sont les gros piliers du porche de zone6_01 :
--     STORE_Z6_Olympus/Facade/Colonne<n>_F1 (futs, Marble #E8DCC6), Colonne<n>_A et les autres pieces Colonne<n>_* (Marble #D9CBB0).
--     zone56_05 et zone156_07 les sautaient (filtre « Colonne »). Ici : futs (_F*) en pierre ocre #CDB48A, autres pieces en ocre fonce #BFA47A, tout en Limestone.
--     Les colonnes blanches du temple (Retouches_03/Temple_Olympus/Olympus_Colonne*) ne sont pas touchees.
--   OPTION (LUMIERES_Z1 = false par defaut) : Brightness des 12 PointLight Map030c_Lumiere_* de la zone 1 de 0,6 a 1,2. A n'activer que sur accord : la vraie cause du
--     lavande des salles est Lighting.Ambient = #C8A5D7 (lu le 10/12), que seul Clement peut changer.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. Attributs Z608_OrigColor / Z608_OrigMat (pieces), Z608_OrigBright (lumieres). Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local LUMIERES_Z1 = false
local DEV_PLACE_ID = 131580149465482

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local map = workspace:FindFirstChild("Map")
local fac = map and map:FindFirstChild("Zone_6") and map.Zone_6:FindFirstChild("STORE_Z6_Olympus") and map.Zone_6.STORE_Z6_Olympus:FindFirstChild("Facade")
local z1 = map and map:FindFirstChild("Zone_1")
if not fac then note("! Map/Zone_6/STORE_Z6_Olympus/Facade absent"); return fin() end
local rec = (not DRY_RUN) and CH:TryBeginRecording("zone156_08 " .. MODE) or nil
local function finRec() if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end end

local piliers = {}
for _, p in fac:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Colonne%d+_") and #CS:GetTags(p) == 0 then piliers[#piliers + 1] = p end
end
local lampes = {}
if z1 then
	for _, d in z1:GetDescendants() do
		if d:IsA("PointLight") and d.Parent and d.Parent.Name:match("^Map030c_Lumiere_") then lampes[#lampes + 1] = d end
	end
end

if MODE == "RESTAURER" then
	local n, m = 0, 0
	for _, p in piliers do
		if p:GetAttribute("Z608_OrigColor") then
			n += 1
			if not DRY_RUN then
				p.Color = p:GetAttribute("Z608_OrigColor"); p.Material = Enum.Material[p:GetAttribute("Z608_OrigMat")]
				p:SetAttribute("Z608_OrigColor", nil); p:SetAttribute("Z608_OrigMat", nil)
			end
		end
	end
	for _, l in lampes do
		if l:GetAttribute("Z608_OrigBright") then
			m += 1
			if not DRY_RUN then l.Brightness = l:GetAttribute("Z608_OrigBright"); l:SetAttribute("Z608_OrigBright", nil) end
		end
	end
	finRec()
	note(("RESTAURER%s : %d piece(s) de pilier, %d lumiere(s)."):format(DRY_RUN and " (a sec)" or "", n, m))
	return fin()
end

local nF, nA, deja = 0, 0, 0
local noms = {}
for _, p in piliers do
	if p:GetAttribute("Z608_OrigColor") then deja += 1 end
	local fut = p.Name:match("^Colonne%d+_F") ~= nil
	if fut then nF += 1 else nA += 1 end
	if #noms < 10 then noms[#noms + 1] = p.Name end
	if not DRY_RUN then
		if p:GetAttribute("Z608_OrigColor") == nil then p:SetAttribute("Z608_OrigColor", p.Color); p:SetAttribute("Z608_OrigMat", p.Material.Name) end
		p.Color = Color3.fromHex(fut and "#CDB48A" or "#BFA47A"); p.Material = Enum.Material.Limestone
	end
end
note(("Olympus : %d fut(s) de pilier en #CDB48A, %d autre(s) piece(s) de pilier en #BFA47A (%s)."):format(nF, nA, table.concat(noms, ", ")))
if nF == 0 then note("! aucun fut Colonne<n>_F* sous STORE_Z6_Olympus/Facade") end
if deja > 0 then note(("[DEJA] %d piece(s) deja passees : couleur d'origine gardee."):format(deja)) end

local nl = 0
if LUMIERES_Z1 then
	for _, l in lampes do
		nl += 1
		if not DRY_RUN then
			if l:GetAttribute("Z608_OrigBright") == nil then l:SetAttribute("Z608_OrigBright", l.Brightness) end
			l.Brightness = 1.2
		end
	end
	if nl == 0 then note("! aucune PointLight Map030c_Lumiere_* en zone 1 : zone156_07 est-il pose ?") end
end
note(("Option lumieres zone 1 : %s (%d lumiere(s))."):format(LUMIERES_Z1 and "OUI" or "non", nl))
finRec()
note(("%s : %d piece(s) de pilier, %d lumiere(s)."):format(DRY_RUN and "A SEC (rien n'a change)" or "ECRIT", #piliers, nl))
return fin()

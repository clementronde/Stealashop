--!nocheck
-- Retire TOUS les tags CollectionService des objets sous ServerStorage/MapBackups (10/12, lot DEV 5 : une copie taguee ZoneGate de la zone 2 dans
-- MapBackups/2026-12-10_map012d_ZoneGate_2 faisait un ZoneGate en double ; CollectionService:GetTagged voit aussi ServerStorage, le code pourrait la lire).
-- v2 (lot v2154) : aussi ServerStorage/_ANCIENNES_ZONES et ServerStorage/_GREYBOX_REMPLACE (12 anciens NPCStore, NightWall, SafeZone, 6 PlayerPlot, 6 TruckSpawn
-- encore lus par AdminService, DisguiseService, FortuneTowerService...). JAMAIS ReplicatedStorage/Assets (PLOT_Shop est le modele que le code clone).
-- Chaque objet garde ses tags dans l'attribut texte Tags_Orig (noms separes par « | ») ; RESTAURER les remet. Rien n'est deplace ni detruit.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord : nombre d'objets et de tags par nom. Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local SEP = "|"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local mb = game:GetService("ServerStorage"):FindFirstChild("MapBackups")
if not mb then note("! ServerStorage/MapBackups absent"); return fin() end

local RACINES = { mb }
for _, nom in { "_ANCIENNES_ZONES", "_GREYBOX_REMPLACE" } do
	local r = game:GetService("ServerStorage"):FindFirstChild(nom)
	if r then RACINES[#RACINES + 1] = r else note("(info) ServerStorage/" .. nom .. " absent") end
end
local liste = {}
for _, r in RACINES do
	liste[#liste + 1] = r
	for _, d in r:GetDescendants() do liste[#liste + 1] = d end
end
local rec = (not DRY_RUN) and CH:TryBeginRecording("retirer_tags_sauvegardes " .. MODE) or nil
local nObj, nTag, parNom, deja = 0, 0, {}, 0

for idx, inst in liste do
	if MODE == "RESTAURER" then
		local t = inst:GetAttribute("Tags_Orig")
		if type(t) == "string" and t ~= "" then
			nObj += 1
			for nm in string.gmatch(t, "[^" .. SEP .. "]+") do
				nTag += 1; parNom[nm] = (parNom[nm] or 0) + 1
				if not DRY_RUN then CS:AddTag(inst, nm) end
			end
			if not DRY_RUN then inst:SetAttribute("Tags_Orig", nil) end
		end
	else
		local tags = CS:GetTags(inst)
		if #tags > 0 then
			nObj += 1
			for _, nm in tags do nTag += 1; parNom[nm] = (parNom[nm] or 0) + 1 end
			if inst:GetAttribute("Tags_Orig") then deja += 1 end
			if not DRY_RUN then
				local ancien = inst:GetAttribute("Tags_Orig")
				local tout = (type(ancien) == "string" and ancien ~= "") and (ancien .. SEP .. table.concat(tags, SEP)) or table.concat(tags, SEP)
				inst:SetAttribute("Tags_Orig", tout)
				for _, nm in tags do CS:RemoveTag(inst, nm) end
			end
		end
	end
	if idx % 3000 == 0 then task.wait() end
end
if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end

local noms = {}
for nm, c in parNom do noms[#noms + 1] = ("%s %d"):format(nm, c) end
table.sort(noms)
note(("%s%s : %d objet(s) parcouru(s) sous MapBackups, _ANCIENNES_ZONES et _GREYBOX_REMPLACE, %d objet(s) avec tags, %d tag(s) %s."):format(MODE, DRY_RUN and " A SEC (rien n'a change)" or " ECRIT",
	#liste, nObj, nTag, MODE == "RESTAURER" and "remis" or "retires"))
note("par nom : " .. (#noms > 0 and table.concat(noms, ", ") or "aucun"))
if deja > 0 then note(("[DEJA] %d objet(s) avaient deja Tags_Orig : les nouveaux tags y sont ajoutes."):format(deja)) end
-- controle : plus aucun tag sous MapBackups apres l'ecriture
if MODE == "POSER" and not DRY_RUN then
	local reste = 0
	for _, i in liste do if #CS:GetTags(i) > 0 then reste += 1 end end
	if reste > 0 then note(("! %d objet(s) portent encore un tag dans les 3 dossiers"):format(reste)) else note("controle : 0 tag restant dans les 3 dossiers.") end
end
-- information : objets tagues ailleurs dans ServerStorage (hors MapBackups), par exemple _ANCIENNES_ZONES ; rien n'y est change
do
	local ss, autres = game:GetService("ServerStorage"), {}
	for _, tg in { "NPCStore", "ZoneGate", "NightWall", "NightPatrol", "SafeZone", "PlayerPlot", "TruckSpawn" } do
		local n = 0
		for _, x in CS:GetTagged(tg) do
			local dedans = false
			for _, r in RACINES do if x:IsDescendantOf(r) then dedans = true end end
			if x:IsDescendantOf(ss) and not dedans then n += 1 end
		end
		if n > 0 then autres[#autres + 1] = ("%s %d"):format(tg, n) end
	end
	note("info, ailleurs dans ServerStorage (non touche) : " .. (#autres > 0 and table.concat(autres, ", ") or "aucun tag du contrat"))
end
return fin()

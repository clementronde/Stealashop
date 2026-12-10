--!nocheck
-- zone4_21 : RANGE les empreintes de dinosaure de la rue de la zone 4 (Map/Zone_4/.../Rue_Empreintes) dans ServerStorage/MapBackups (lot v2154, rue_z4_v2 :
-- elles se lisent encore comme des planches apres zone4_20 : vues depuis la hauteur d'un perso, des dalles plates de 6 x 20 a ras du sol ne font pas des pieds).
-- Rien n'est detruit : le dossier entier est deplace, son ancien parent garde dans l'attribut _Parent ; RESTAURER le remet.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local SAUVE = "2026-12-10_zone4_21_empreintes"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CH = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local mb = SS:FindFirstChild("MapBackups")
local rec = (not DRY_RUN) and CH:TryBeginRecording("zone4_21 " .. MODE) or nil
local function finRec() if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end end

if MODE == "RESTAURER" then
	local bk = mb and mb:FindFirstChild(SAUVE)
	local d = bk and bk:FindFirstChild("Rue_Empreintes")
	if not d then note("! rien a restaurer (MapBackups/" .. SAUVE .. "/Rue_Empreintes absent)"); return fin() end
	local chemin = d:GetAttribute("_Parent")
	local parent = workspace
	for s in string.gmatch(chemin or "", "[^%.]+") do if s ~= "Workspace" then parent = parent and parent:FindFirstChild(s) end end
	if not parent then note("! ancien parent introuvable : " .. tostring(chemin)); return fin() end
	if not DRY_RUN then d.Parent = parent; d:SetAttribute("_Parent", nil) end
	finRec()
	note(("RESTAURER%s : Rue_Empreintes remis dans %s."):format(DRY_RUN and " (a sec)" or "", chemin))
	return fin()
end

local z4 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_4")
local d = z4 and z4:FindFirstChild("Rue_Empreintes", true)
if not d then
	if mb and mb:FindFirstChild(SAUVE) then note("[DEJA] empreintes deja rangees.") else note("! Map/Zone_4/.../Rue_Empreintes absent") end
	return fin()
end
local n, tags = 0, 0
for _, p in d:GetDescendants() do
	if p:IsA("BasePart") then n += 1 end
	tags += #game:GetService("CollectionService"):GetTags(p)
end
note(("Rue_Empreintes (%s) : %d piece(s), %d tag(s)."):format(d:GetFullName(), n, tags))
if tags > 0 then note("! des pieces portent des tags : ne pas ranger sans les retirer (retirer_tags_sauvegardes)") end
if not DRY_RUN and tags == 0 then
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local bk = mb:FindFirstChild(SAUVE) or Instance.new("Folder")
	bk.Name = SAUVE; bk.Parent = mb
	d:SetAttribute("_Parent", d.Parent:GetFullName())
	d.Parent = bk
end
finRec()
note(DRY_RUN and "A SEC : rien n'a change." or ("ECRIT : range dans ServerStorage/MapBackups/" .. SAUVE .. "."))
return fin()

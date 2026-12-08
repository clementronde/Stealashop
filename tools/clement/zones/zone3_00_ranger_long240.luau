--!nocheck
-- Zone 3 Noel, script 00 : RANGER le vieux pilote _PROTO_ZONE1_LONG240 (map-zones, 07/12).
-- Pourquoi : ce pilote (x 3150 a 3480, 7 635 descendants : hub, rue de 240, tours d'horloge, chateau d'eau, maisons) occupe la boite de la zone 3 (x 3010 a 3324)
--   et de la zone 4 qui suivra. La zone 1 validee est _PROTO_ZONE1_LONG (x 2430 a 2630) ; LONG240 n'est plus qu'un ancien essai.
-- Ce que fait le script (et rien d'autre) : il DEPLACE (changement de parent, rien n'est supprime ni modifie) Workspace/_PROTO_ZONE1_LONG240
--   dans ServerStorage/MapBackups/<date>_LONG240_pilote_range, et compte les descendants avant et apres. Reversible : remettre le dossier dans Workspace.
-- A LANCER SEULEMENT APRES LE OUI DE CLEMENT : ACCORD_CLEMENT = false par defaut, le script s'arrete.
local ACCORD_CLEMENT = false
local DATE = "2026-12-07"
local DEV_PLACE_ID = 131580149465482
local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z3 00] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
if not ACCORD_CLEMENT then
	note("[Z3 00] ARRET : pas d'accord de Clement (ACCORD_CLEMENT = false). Rien n'a ete touche.")
	return fin()
end
local z = workspace:FindFirstChild("_PROTO_ZONE1_LONG240")
if not z then
	note("[Z3 00] _PROTO_ZONE1_LONG240 n'est plus dans le Workspace : rien a ranger.")
	return fin()
end
local avant = #z:GetDescendants()
local SS = game:GetService("ServerStorage")
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS
end
local nom = DATE .. "_LONG240_pilote_range"
local n = 1
while mb:FindFirstChild(nom) do n += 1; nom = ("%s_LONG240_pilote_range_%d"):format(DATE, n) end
local boite = Instance.new("Folder")
boite.Name = nom
boite.Parent = mb
z.Parent = boite
local apres = #z:GetDescendants()
note(("[Z3 00] _PROTO_ZONE1_LONG240 range dans ServerStorage/MapBackups/%s : %d descendants avant, %d apres%s."):format(nom, avant, apres, avant == apres and "" or " : ECART"))
note(workspace:FindFirstChild("_PROTO_ZONE1_LONG240") == nil and "Le Workspace ne contient plus LONG240." or "ATTENTION : LONG240 est encore dans le Workspace.")
note("Sauvegarder le .rbxl et ajouter la ligne du journal de Studio. Pour annuler : remettre le dossier dans Workspace.")
return fin()

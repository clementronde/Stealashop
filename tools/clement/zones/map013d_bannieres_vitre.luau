--!nocheck
-- MAP-013d : retire les bannieres a tete de mort posees contre la vitre des deux navires de la zone 2.
-- Contexte : controle 04 de MAP-013c (10/12) : 2 ECHEC dus aux 7 pieces Salle_Z2/Decor/Banniere_* de chaque navire,
-- posees le 07/12 par zone2_navire_salle_pirate.luau (MAP-002 phase 1d) au-dessus de l'ancienne vitre ; la vitre
-- passee a 77 x 34 les a mises devant le verre (0,25 stud). Doublon du drapeau a tete de mort de map013c_02.
-- Decision du chef Map (10/12) : on les retire (rien devant les vitres). Elles ne sont pas detruites :
-- elles vont dans ServerStorage/MapBackups/<DATE>_map013d_bannieres/<navire>, avec l'attribut OrigParent.
-- RESTAURER = true les remet a leur place d'origine.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true : releve seulement.
-- Apres l'ecriture, relancer map013c_04_navires_controle.luau : attendu 22 OK, 0 ECHEC.
local DRY_RUN = true
local RESTAURER = false
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local ATTENDU_PAR_NAVIRE = 7

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP-013d] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
note(("[MAP-013d] bannieres devant la vitre : %s"):format(RESTAURER and "RESTAURER" or (DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE")))

local MB = SS:FindFirstChild("MapBackups")
local NOM_SAUV = DATE .. "_map013d_bannieres"

if RESTAURER then
	local sauv = MB and MB:FindFirstChild(NOM_SAUV)
	if not sauv then
		note("ARRET : sauvegarde MapBackups/" .. NOM_SAUV .. " absente. Rien n'a ete touche.")
		return fin()
	end
	local rec = CS:TryBeginRecording("MAP013d_restaurer")
	local n, perdus = 0, 0
	for _, p in sauv:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("OrigParent") then
			local cible = game
			for seg in string.gmatch(p:GetAttribute("OrigParent"), "[^%.]+") do
				cible = cible and cible:FindFirstChild(seg)
			end
			if cible then p.Parent = cible; n += 1 else perdus += 1 end
		end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("   %d pieces remises ; %d sans parent retrouve (restees en sauvegarde)."):format(n, perdus))
	return fin()
end

-- 1. releve : navires de Map/Zone_2, dossier Salle_Z2/Decor, pieces Banniere_*
local map = workspace:FindFirstChild("Map")
local Z2 = map and map:FindFirstChild("Zone_2")
if not Z2 then
	note("ARRET : Workspace/Map/Zone_2 absent. Rien n'a ete touche.")
	return fin()
end
local parNavire, total, bloquant = {}, 0, false
for _, decor in Z2:GetDescendants() do
	if decor.Name == "Decor" and decor.Parent and decor.Parent.Name == "Salle_Z2" then
		local navire = decor.Parent.Parent
		local liste = {}
		for _, p in decor:GetChildren() do
			if p:IsA("BasePart") and p.Name:match("^Banniere_") then
				if #Tags:GetTags(p) > 0 then
					note(("   A LA MAIN : %s porte un tag (%s), non touche."):format(p:GetFullName(), table.concat(Tags:GetTags(p), ",")))
					bloquant = true
				elseif p:FindFirstChildWhichIsA("Script", true) or p:FindFirstChildWhichIsA("LocalScript", true) then
					note("   A LA MAIN : " .. p:GetFullName() .. " contient un script, non touche.")
					bloquant = true
				else
					liste[#liste + 1] = p
				end
			end
		end
		parNavire[#parNavire + 1] = { navire = navire, liste = liste }
		total += #liste
		note(("1. %s : %d pieces Banniere_* (attendu %d)."):format(navire.Name, #liste, ATTENDU_PAR_NAVIRE))
	end
end
if #parNavire == 0 then
	note("ARRET : aucun Salle_Z2/Decor trouve dans Zone_2. Rien n'a ete touche.")
	return fin()
end
for _, e in parNavire do
	if #e.liste ~= ATTENDU_PAR_NAVIRE then
		note(("   ATTENTION : %s n'a pas %d bannieres ; rien n'est ecrit tant que ce n'est pas regarde."):format(e.navire.Name, ATTENDU_PAR_NAVIRE))
		bloquant = true
	end
end
if bloquant then
	note("ARRET : point a regarder ci-dessus. Rien n'a ete touche.")
	return fin()
end
if DRY_RUN then
	note(("[MAP-013d] DRY_RUN termine : %d pieces seraient rangees dans MapBackups/%s. Attendu : 14 (7 par navire)."):format(total, NOM_SAUV))
	return fin()
end

-- 2. ecriture : deplacement vers la sauvegarde (rien n'est detruit)
if not MB then
	MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS
end
local sauv = MB:FindFirstChild(NOM_SAUV)
if sauv then
	note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (deja lance ?). Rien n'a ete touche.")
	return fin()
end
local rec = CS:TryBeginRecording("MAP013d_bannieres")
sauv = Instance.new("Folder"); sauv.Name = NOM_SAUV; sauv.Parent = MB
local n = 0
for _, e in parNavire do
	local dossier = Instance.new("Folder"); dossier.Name = e.navire.Name; dossier.Parent = sauv
	for _, p in e.liste do
		p:SetAttribute("OrigParent", p.Parent:GetFullName())
		p.Parent = dossier
		n += 1
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("2. %d pieces rangees dans MapBackups/%s (OrigParent pose)."):format(n, NOM_SAUV))
note("   Relancer map013c_04_navires_controle.luau : attendu 22 OK, 0 ECHEC. Puis save_place.")
return fin()

--!nocheck
-- MAP-009, script 10 : les cinq figurants du DEV perdent leur dossier Animations (deuxieme passe, map-zones, 09/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES les scripts 05 a 07. Les scripts 01 a 07 ne se relancent pas.
-- Retour du Chef (09/12) : les figurants sont fixes, et leurs dossiers Animations ajoutent 15 lignes au ContractChecker. Les originaux du LAB gardent les leurs.
-- Ce que fait le script : dans _PROTO_ZONE2_PIRATE_V6/Figurants et _PROTO_ZONE3_NOEL/Figurants, detruit le dossier "Animations" de chaque modele (passant et vigile
-- pirates, lutins rouge et vert, pingouin). Rien d'autre : l'Humanoid, l'Animator, les pieces et la pose ne bougent pas. Le vrai deplacement et les animations se rebranchent
-- au portage (texte de liaison de MAP-009) : les ID restent a lire dans le LAB (lutins : OBJ-010 ; pingouin Idle 125410482115416, Walk 100898033368469 ; passant pirate : ANIM-002).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_figurants_sans_anims (les deux dossiers Figurants entiers). Un second lancement ne fait rien (attribut MAP009_FIG_SANS_ANIM sur chaque pilote).
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-09"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 10] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local PILOTES = { "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE3_NOEL" }
local targets = {}
for _, nm in PILOTES do
	local p = workspace:FindFirstChild(nm)
	local f = p and p:FindFirstChild("Figurants")
	if f then
		if p:GetAttribute("MAP009_FIG_SANS_ANIM") then
			note(("[MAP009 10] %s : deja fait (attribut MAP009_FIG_SANS_ANIM)."):format(nm))
		else
			targets[#targets + 1] = { pilote = p, figs = f }
		end
	else
		note(("[MAP009 10] %s : pas de dossier Figurants, rien a faire."):format(nm))
	end
end
if #targets == 0 then
	note("[MAP009 10] rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_10 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_figurants_sans_anims"
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = Instance.new("Folder")
bk.Name = nm
bk.Parent = mb
for _, t in targets do
	local c = t.figs:Clone()
	c.Name = t.pilote.Name .. "_Figurants"
	c.Parent = bk
end
note(("[MAP009 10] sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))
local nFig, nRemoved, nAnimLines = 0, 0, 0
for _, t in targets do
	for _, m in t.figs:GetChildren() do
		nFig += 1
		local af = m:FindFirstChild("Animations")
		if af then
			local n = 0
			for _, d in af:GetDescendants() do if d:IsA("Animation") then n += 1 end end
			nAnimLines += n
			af:Destroy()
			nRemoved += 1
			note(("   %s/%s : dossier Animations retire (%d animation(s))."):format(t.pilote.Name, m.Name, n))
		else
			note(("   %s/%s : pas de dossier Animations."):format(t.pilote.Name, m.Name))
		end
	end
	t.pilote:SetAttribute("MAP009_FIG_SANS_ANIM", true)
end
local still = 0
for _, t in targets do
	for _, d in t.figs:GetDescendants() do
		if d:IsA("Animation") or (d:IsA("Folder") and d.Name == "Animations") then still += 1 end
	end
end
note(("[MAP009 10] fait : %d figurant(s), %d dossier(s) Animations retire(s) (%d animation(s)) ; il en reste %d (0 attendu)."):format(nFig, nRemoved, nAnimLines, still))
CS:SetWaypoint("map009_10 fin")
return fin()

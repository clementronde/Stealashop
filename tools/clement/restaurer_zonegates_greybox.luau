--!nocheck
-- L-924 (15/12) : remet Workspace/Greybox/Corridor/Zone_1..6/ZoneGate_n (tag ZoneGate + attribut Zone) quand la place les a perdus.
-- Constat du 15/12 (DEV v2631, lecture seule) : 0 piece taguee ZoneGate, Workspace/Greybox ne contient plus que Safe (vide), Corridor absent. La map (Map/Zone_1..6) est, elle, a l'etat
-- du lot n° 6 de MAP-036 (zones 205 / 220 / 235 / 250,6, vitrines au milieu). Ni le journal ni un script ne disent qui a retire Corridor : le ContractChecker passe de 26 a 49 problemes
-- entre DEV v2477 et v2495 (14/12 au soir), « ecart non investigue » (journal, lot de pose F2R 5/5).
--
-- SOURCES (les sauvegardes de MapBackups sont des clones SANS tag ; le tag est dans l'attribut Map036_Tags, le script repose le tag) :
--   zone 1 : 2026-12-13_map036_avant / Greybox__Corridor__Zone_1 / ZoneGate_1 (x 30,4 : meme x que la place, voir PLAN001_D9)
--   zone 2 : 2026-12-13_map036_z2_avant / Greybox__Corridor__Zone_2 / ZoneGate_2 (x 138,2 : apres le recentrage de la zone 2, inchange depuis)
--   zones 3 a 6 : 2026-12-13_MAP036_z3-6_avant / Greybox__Corridor__Zone_n / ZoneGate_n (x 328,2 / 553,2 / 783,2 / 1033,2 AVANT le lot 6)
-- Les arches sont posees aux x de l'ETAT ACTUEL : 30,4 / 138,2 / 328,2 / 533,2 / 753,2 / 988,2 (lot n° 6 de MAP-036, journal du 13/12 ; PLAN001_D9 les relit a 30,4 / 138,2 / 328,2 /
-- 753,2 / 988,2 le 14/12). Seul le x change (PivotTo) ; y et z du pivot restent ceux de la sauvegarde (0).
-- POTEAUX : PLAN-001 D9 (14/12, lot n° 9) a retire Pillar_N et Pillar_S des arches (le SignPart transparent reste, lu par le code). KEEP_PILLARS = false les retire donc aussi de la copie.
-- RONDES : les points NightPatrol_Z2/Z4/Z5/Z6_A et _B etaient dans Greybox/Corridor/Zone_n. Ils manquent aussi (seules les rondes Map/Zone_1 et Zone_3 existent). RESTORE_PATROLS = false
-- par defaut : leurs x apres le lot 6 ne sont dans aucune sauvegarde (zone 2 : sauvegarde z2_avant, x gardes ; zones 4 a 6 : x de z3-6_avant remis a l'echelle de la zone, APPROXIMATIFS).
-- Ne touche jamais Map/*, Greybox/Safe, ni les 4 dossiers d'Ironix, Lighting, scripts. Rien n'est ecrase : une arche deja presente (tag ou nom) est laissee telle quelle.
-- Sauvegarde AVANT ecriture : ServerStorage/MapBackups/<DATE>_restaurer_zonegates_avant (clone de Workspace/Greybox tel qu'il est, sans tag).
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
-- MODE = "RESTAURER" (defaut) ou "ANNULER" (retire ce que ce script a pose : attribut RestaureL924, puis Corridor s'il est vide).
-- APRES : ContractChecker (LogService.MessageOut + require(...).Start()), save_place, ligne au journal.
local DRY_RUN = true
local MODE = "RESTAURER"
local KEEP_PILLARS = false
local RESTORE_PATROLS = false
local DATE = "2026-12-15"

local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060

-- zone, sauvegarde, dossier source, x cible de l'arche, x de l'arche dans la sauvegarde (controle), x de l'arche suivante (ou fin du couloir, 1238,8) pour la mise a l'echelle des rondes
local ZONES = {
	{ z = 1, bk = "2026-12-13_map036_avant", src = "Greybox__Corridor__Zone_1", x = 30.4, from = 30.4, nextX = 138.2 },
	{ z = 2, bk = "2026-12-13_map036_z2_avant", src = "Greybox__Corridor__Zone_2", x = 138.2, from = 138.2, nextX = 328.2 },
	{ z = 3, bk = "2026-12-13_MAP036_z3-6_avant", src = "Greybox__Corridor__Zone_3", x = 328.2, from = 328.2, nextX = 533.2 },
	{ z = 4, bk = "2026-12-13_MAP036_z3-6_avant", src = "Greybox__Corridor__Zone_4", x = 533.2, from = 553.2, nextX = 753.2, oldLen = 230.0 },
	{ z = 5, bk = "2026-12-13_MAP036_z3-6_avant", src = "Greybox__Corridor__Zone_5", x = 753.2, from = 783.2, nextX = 988.2, oldLen = 250.0 },
	{ z = 6, bk = "2026-12-13_MAP036_z3-6_avant", src = "Greybox__Corridor__Zone_6", x = 988.2, from = 1033.2, nextX = 1238.8, oldLen = 250.6 },
}
local PATROL_ZONES = { [2] = true, [4] = true, [5] = true, [6] = true } -- zones 1 et 3 : rondes deja dans Map/Zone_n/Rondes_Nuit

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[ZG] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[ZG] ARRET : Play en cours, Edit seulement."); return fin() end

local function gb() return workspace:FindFirstChild("Greybox") end
local function corridor() local g = gb(); return g and g:FindFirstChild("Corridor") end

-- ======================================================================================= ANNULER
if MODE == "ANNULER" then
	local n = 0
	for _, d in workspace:GetDescendants() do
		if d:GetAttribute("RestaureL924") then n += 1 end
	end
	note(("[ZG] ANNULER : %d objets marques RestaureL924 (arches, rondes, dossiers)."):format(n))
	if DRY_RUN then note("[ZG] DRY_RUN : rien retire."); return fin() end
	local c = corridor()
	if c then
		for _, zf in c:GetChildren() do
			for _, d in zf:GetChildren() do if d:GetAttribute("RestaureL924") then d:Destroy() end end
			if zf:GetAttribute("RestaureL924") and #zf:GetChildren() == 0 then zf:Destroy() end
		end
		if c:GetAttribute("RestaureL924") and #c:GetChildren() == 0 then c:Destroy() end
	end
	note("[ZG] ANNULER : fait. Tags ZoneGate restants : " .. #Tags:GetTagged("ZoneGate"))
	return fin()
end

-- ======================================================================================= RESTAURER
local mb = SSv:FindFirstChild("MapBackups")
if not mb then note("[ZG] ARRET : ServerStorage/MapBackups absent."); return fin() end

-- 1) etat actuel
local nTag = #Tags:GetTagged("ZoneGate")
note(("[ZG] Etat : %d piece(s) taguee(s) ZoneGate ; Workspace/Greybox : %s ; Corridor : %s."):format(nTag, tostring(gb() ~= nil), tostring(corridor() ~= nil)))

-- 2) plan
local plan, problems = {}, 0
for _, Z in ZONES do
	local item = { Z = Z }
	local dejaTag = false
	for _, t in Tags:GetTagged("ZoneGate") do if t:GetAttribute("Zone") == Z.z then dejaTag = true end end
	local c = corridor()
	local zf = c and c:FindFirstChild("Zone_" .. Z.z)
	local dejaNom = zf and zf:FindFirstChild("ZoneGate_" .. Z.z)
	if dejaTag or dejaNom then
		item.skip = "arche deja la (tag ou nom) : non touchee"
	else
		local b = mb:FindFirstChild(Z.bk)
		local sf = b and b:FindFirstChild(Z.src)
		local gate = sf and sf:FindFirstChild("ZoneGate_" .. Z.z)
		if not gate then
			item.err = ("source absente : MapBackups/%s/%s/ZoneGate_%d"):format(Z.bk, Z.src, Z.z)
			problems += 1
		else
			local px = gate:GetPivot().Position.X
			if math.abs(px - Z.from) > 0.3 then
				item.err = ("x de l'arche dans la sauvegarde %.2f, attendu %.1f"):format(px, Z.from)
				problems += 1
			end
			item.gate, item.sf, item.px = gate, sf, px
		end
	end
	plan[#plan + 1] = item
end

-- 3) controle de coherence avec la map actuelle : les magasins de chaque zone sont entre son arche et la suivante
local mapF = workspace:FindFirstChild("Map")
for _, Z in ZONES do
	local zm = mapF and mapF:FindFirstChild("Zone_" .. Z.z)
	if zm then
		local mn, mx = math.huge, -math.huge
		for _, d in zm:GetDescendants() do
			if Tags:HasTag(d, "NPCStore") then
				local x = d:IsA("Model") and d:GetPivot().Position.X or (d:IsA("BasePart") and d.Position.X) or nil
				if x then mn = math.min(mn, x); mx = math.max(mx, x) end
			end
		end
		if mn ~= math.huge then
			local ok = mn > Z.x and mx < Z.nextX
			note(("[ZG] Zone %d : arche x %.1f ; magasins x %.1f..%.1f ; arche suivante / fin x %.1f -> %s"):format(Z.z, Z.x, mn, mx, Z.nextX, ok and "coherent" or "INCOHERENT"))
			if not ok then problems += 1 end
		else
			note(("[ZG] Zone %d : aucun NPCStore lu dans Map/Zone_%d."):format(Z.z, Z.z))
		end
	else
		note(("[ZG] Zone %d : Map/Zone_%d absent."):format(Z.z, Z.z)); problems += 1
	end
end

for _, it in plan do
	local Z = it.Z
	if it.skip then note(("[ZG] Zone %d : %s."):format(Z.z, it.skip))
	elseif it.err then note(("[ZG] ! Zone %d : %s."):format(Z.z, it.err))
	else
		local kids = {}
		for _, c in it.gate:GetChildren() do
			if KEEP_PILLARS or not c.Name:match("^Pillar_") then kids[#kids + 1] = c.Name end
		end
		note(("[ZG] Zone %d : poserait ZoneGate_%d (x %.2f -> %.1f ; enfants %s ; tag ZoneGate ; Zone = %d) depuis MapBackups/%s/%s."):format(Z.z, Z.z, it.px, Z.x, table.concat(kids, "+"), Z.z, Z.bk, Z.src))
	end
end

if RESTORE_PATROLS then
	for _, it in plan do
		local Z = it.Z
		if PATROL_ZONES[Z.z] and it.sf then
			for _, nm in { "NightPatrol_Z" .. Z.z .. "_A", "NightPatrol_Z" .. Z.z .. "_B" } do
				local p = it.sf:FindFirstChild(nm)
				if p then
					local rel = p.Position.X - Z.from
					local s = Z.oldLen and ((Z.nextX - Z.x) / Z.oldLen) or 1
					note(("[ZG] ronde %s : x %.1f -> %.1f (APPROXIMATIF%s)."):format(nm, p.Position.X, Z.x + rel * s, Z.oldLen and ", echelle zone" or ", x gardes"))
				end
			end
		end
	end
end

if problems > 0 then note(("[ZG] ARRET : %d probleme(s), rien ecrit."):format(problems)); return fin() end
if DRY_RUN then note("[ZG] DRY_RUN : rien ecrit. Passer DRY_RUN a false pour poser."); return fin() end

-- 4) sauvegarde de l'etat actuel (Greybox, sans tag)
do
	local name = DATE .. "_restaurer_zonegates_avant"
	local k = 1
	while mb:FindFirstChild(name) do k += 1; name = DATE .. "_restaurer_zonegates_avant_" .. k end
	local f = Instance.new("Folder"); f.Name = name
	local g = gb()
	if g then
		local c = g:Clone()
		for _, d in c:GetDescendants() do for _, t in Tags:GetTags(d) do Tags:RemoveTag(d, t) end end
		c.Name = "Greybox"; c.Parent = f
	else
		f:SetAttribute("Note", "Workspace/Greybox absent avant")
	end
	f.Parent = mb
	note("[ZG] Sauvegarde : MapBackups/" .. name)
end

-- 5) ecriture
local g = gb()
if not g then g = Instance.new("Folder"); g.Name = "Greybox"; g:SetAttribute("RestaureL924", true); g.Parent = workspace end
local c = g:FindFirstChild("Corridor")
if not c then c = Instance.new("Folder"); c.Name = "Corridor"; c:SetAttribute("RestaureL924", true); c.Parent = g end
local poses = 0
for _, it in plan do
	local Z = it.Z
	if not it.skip and not it.err then
		local zf = c:FindFirstChild("Zone_" .. Z.z)
		if not zf then zf = Instance.new("Folder"); zf.Name = "Zone_" .. Z.z; zf:SetAttribute("RestaureL924", true); zf.Parent = c end
		local m = it.gate:Clone()
		for _, d in m:GetDescendants() do for _, t in Tags:GetTags(d) do Tags:RemoveTag(d, t) end end
		for _, t in Tags:GetTags(m) do Tags:RemoveTag(m, t) end
		if not KEEP_PILLARS then
			for _, ch in m:GetChildren() do if ch.Name:match("^Pillar_") then ch:Destroy() end end
		end
		local pv = m:GetPivot()
		m:PivotTo(CFrame.new(Z.x - pv.Position.X, 0, 0) * pv)
		m:SetAttribute("Map036_Tags", nil)
		m:SetAttribute("Zone", Z.z)
		m:SetAttribute("RestaureL924", true)
		m.Parent = zf
		Tags:AddTag(m, "ZoneGate")
		poses += 1
		note(("[ZG] Zone %d : ZoneGate_%d pose a x %.2f."):format(Z.z, Z.z, m:GetPivot().Position.X))
	end
end

if RESTORE_PATROLS then
	for _, it in plan do
		local Z = it.Z
		if PATROL_ZONES[Z.z] and it.sf then
			local zf = c:FindFirstChild("Zone_" .. Z.z)
			if not zf then zf = Instance.new("Folder"); zf.Name = "Zone_" .. Z.z; zf:SetAttribute("RestaureL924", true); zf.Parent = c end
			for _, nm in { "NightPatrol_Z" .. Z.z .. "_A", "NightPatrol_Z" .. Z.z .. "_B" } do
				local p = it.sf:FindFirstChild(nm)
				if p and not zf:FindFirstChild(nm) then
					local q = p:Clone()
					for _, t in Tags:GetTags(q) do Tags:RemoveTag(q, t) end
					local rel = p.Position.X - Z.from
					local s = Z.oldLen and ((Z.nextX - Z.x) / Z.oldLen) or 1
					q.CFrame = q.CFrame + Vector3.new(Z.x + rel * s - p.Position.X, 0, 0)
					q:SetAttribute("Map036_Tags", nil)
					q:SetAttribute("Zone", Z.z)
					q:SetAttribute("RestaureL924", true)
					q.Parent = zf
					Tags:AddTag(q, "NightPatrol")
					note(("[ZG] ronde %s posee a x %.1f (approximatif)."):format(nm, q.Position.X))
				end
			end
		end
	end
end

-- 6) controle
local seen = {}
for _, t in Tags:GetTagged("ZoneGate") do seen[#seen + 1] = ("Zone %s x %.1f"):format(tostring(t:GetAttribute("Zone")), t:GetPivot().Position.X) end
table.sort(seen)
note(("[ZG] FAIT : %d arche(s) posee(s). Tags ZoneGate maintenant : %d (%s)."):format(poses, #Tags:GetTagged("ZoneGate"), table.concat(seen, " ; ")))
note("[ZG] A faire : ContractChecker (attendu : ZoneGate 6 sur 6), save_place, journal. Annuler : MODE = \"ANNULER\".")
return fin()

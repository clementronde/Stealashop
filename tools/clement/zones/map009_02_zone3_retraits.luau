--!nocheck
-- MAP-009, script 02 : zone 3 (Noel), retraits et coupure droite avec la zone 2 (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio.
-- Demande de Clement (08/12) : « on retire le texte sur le sol slow village, ... on retire le panneau d'entree entre zone de sable et zone de montagne,
-- ... et on fait des coupures straight ».
-- Ce que fait le script (pilote _PROTO_ZONE3_NOEL seulement) :
--   1. retire l'arche « WINTER VILLAGE » : Z3_Rue/Rue/Arche (piliers, socles, poutre, poutre de neige, 2 banderoles avec leur texte, 15 lumieres)
--      et toute autre piece du pilote nommee Arche_* ; le damier de la rue (Marque_Damier*) qui marquait le seuil de l'arche part avec ;
--   2. retire les textes peints au sol : Z3_Retouches/Textes_Sol (plaques et SurfaceGui « SLOW » et « VILLAGE ») et Z3_Repasse/Textes_Sol ;
--      puis cherche d'autres textes au sol (SurfaceGui sur une face du dessus ou du dessous, avec un TextLabel ou une image) et les retire s'ils sont
--      sur une piece plate de rue (sinon : seulement listes) ;
--   3. retire la transition douce de sable sur la neige (Z3_Retouches/Transition_Douce : 68 langues de sable) ;
--   4. coupure droite a x 3010 entre le sable de la zone 2 (fini a x 3010) et la neige : les pieces plates du sol de la zone 3 (neige, dalles, bordures,
--      traces, marquages ; liste blanche de dossiers) qui commencent avant x 3010 sont raccourcies pour commencer a x 3010 ; celles qui sont entierement avant
--      x 3010 sont retirees. Seules les pieces plates alignees sur les axes sont raccourcies (jamais une piece tournee, jamais un decor).
-- Rien n'est cree. Aucun Script, aucun Highlight, aucun tag. Lighting, Workspace/Map, zones 1 et 2 intacts.
-- Pour Ironix : la porte de zone ZoneGate de la zone 3 (prevue sur l'arche, L-655) devra etre une piece invisible au portage (voir la tache).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_MAP009_zone3_retraits (le pilote entier). Un second lancement ne fait rien (attribut MAP009_Z3_RETRAITS).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local X_CUT = 3010
local RETIRER_DAMIER = true
local DATE = "2026-12-08"
-- dossiers (chemins sous le pilote) dont les pieces plates sont coupees a x 3010
local PLAT_LISTE = {
	"Sol", "Z3_Rue/Rue/Berges", "Z3_Rue/Rue/Details", "Z3_Rue/Rue/Marques", "Z3_Repasse/Sol_Dalles", "Z3_Repasse/Traces",
	"Z3_Retouches/Route", "Z3_Retouches/Traces_Route", "Z3_Retouches/Dalles_Comblees", "Z3_Facades/Sol_Fond",
}
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 02] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Z3_Rue") and pilote:FindFirstChild("Sol") and pilote:FindFirstChild("Z3_Retouches")) then
	note("[MAP009 02] ARRET : pilote de la zone 3 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z3_RETRAITS") then
	note("[MAP009 02] deja fait (attribut MAP009_Z3_RETRAITS) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_02 debut")

local function aabb(p)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local s = p.Size
	local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) / 2
	return x - hx, x + hx, y - hy, y + hy, z - hz, z + hz
end
local function pathFolder(path)
	local cur = pilote
	for seg in path:gmatch("[^/]+") do
		cur = cur and cur:FindFirstChild(seg)
	end
	return cur
end
local function countParts(inst)
	local n = 0
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	if inst:IsA("BasePart") then n += 1 end
	return n
end

-- ---------------------------------------------------------------- sauvegarde
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_zone3_retraits"
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
local nBefore, pBefore = #pilote:GetDescendants(), countParts(pilote)
note(("[MAP009 02] sauvegarde : MapBackups/%s (%d descendants). Pilote avant : %d pieces."):format(nm, #bk:GetDescendants(), pBefore))

-- ---------------------------------------------------------------- liste de tous les textes du pilote (pour le compte rendu)
note("[MAP009 02] TEXTES presents dans le pilote avant retrait (TextLabel) :")
local nTxt = 0
for _, d in pilote:GetDescendants() do
	if d:IsA("TextLabel") or d:IsA("TextButton") then
		nTxt += 1
		local host = d:FindFirstAncestorWhichIsA("BasePart")
		note(("   %s = « %s »"):format(host and host:GetFullName() or d:GetFullName(), d.Text))
	end
end
note(("   %d texte(s)."):format(nTxt))

-- ---------------------------------------------------------------- 1. arche
local nArche = 0
local archeFolder = pathFolder("Z3_Rue/Rue/Arche")
if archeFolder then
	nArche += countParts(archeFolder)
	archeFolder:Destroy()
end
for _, d in pilote:GetDescendants() do
	if d.Parent and d:IsA("BasePart") and d.Name:match("^Arche_") then
		d:Destroy()
		nArche += 1
	end
end
local nDamier = 0
if RETIRER_DAMIER then
	for _, d in pilote:GetDescendants() do
		if d.Parent and d:IsA("BasePart") and d.Name:match("^Marque_Damier") then
			d:Destroy()
			nDamier += 1
		end
	end
end
note(("[MAP009 02] arche retiree : %d pieces ; damier du seuil retire : %d pieces."):format(nArche, nDamier))

-- ---------------------------------------------------------------- 2. textes au sol
local nSol = 0
for _, path in { "Z3_Retouches/Textes_Sol", "Z3_Repasse/Textes_Sol" } do
	local f = pathFolder(path)
	if f then
		nSol += countParts(f)
		f:Destroy()
	end
end
note(("[MAP009 02] textes au sol retires (dossiers Textes_Sol, SLOW et VILLAGE) : %d pieces."):format(nSol))
-- autres textes ou images peints sur le dessus ou le dessous d'une piece plate
local extra, listed = 0, {}
for _, d in pilote:GetDescendants() do
	if d.Parent and d:IsA("SurfaceGui") and (d.Face == Enum.NormalId.Top or d.Face == Enum.NormalId.Bottom) then
		local host = d:FindFirstAncestorWhichIsA("BasePart")
		local hasText = false
		for _, c in d:GetDescendants() do
			if c:IsA("TextLabel") or c:IsA("ImageLabel") or c:IsA("TextButton") then hasText = true end
		end
		if host and hasText then
			if host.Size.Y <= 0.6 and not host:IsDescendantOf(pilote.GAB_Magasin_Nord) and not host:IsDescendantOf(pilote.GAB_Magasin_Sud) then
				extra += 1
				listed[#listed + 1] = "retire " .. host:GetFullName()
				host:Destroy()
			else
				listed[#listed + 1] = "laisse " .. host:GetFullName()
			end
		end
	end
end
for _, d in pilote:GetDescendants() do
	if d.Parent and d:IsA("BasePart") and (d.Name:match("^Texte_Slow") or d.Name:match("^Texte_Village") or d.Name:match("^Plaque.*Slow") or d.Name:match("^Plaque.*Village")) then
		listed[#listed + 1] = "retire (nom) " .. d:GetFullName()
		d:Destroy()
		extra += 1
	end
end
note(("   autres textes au sol : %d retire(s) %s"):format(extra, #listed > 0 and ("(" .. table.concat(listed, " ; ", 1, math.min(8, #listed)) .. ")") or ""))

-- ---------------------------------------------------------------- 3. transition douce de sable
local nTr = 0
local td = pathFolder("Z3_Retouches/Transition_Douce")
if td then
	nTr += countParts(td)
	td:Destroy()
end
note(("[MAP009 02] transition douce de sable retiree : %d pieces."):format(nTr))

-- ---------------------------------------------------------------- 4. coupure droite a x X_CUT
local shortened, deleted, skippedRot = 0, 0, 0
local perFolder = {}
for _, path in PLAT_LISTE do
	local f = pathFolder(path)
	if f then
		local list = {}
		if f:IsA("BasePart") then list[1] = f end
		for _, d in f:GetDescendants() do if d:IsA("BasePart") then list[#list + 1] = d end end
		local s, dl = 0, 0
		for _, p in list do
			local xa, xb, ya, yb = aabb(p)
			if xa < X_CUT - 0.05 and p.Parent then
				local flat = p.ClassName == "Part" and p.Shape == Enum.PartType.Block and p.Size.Y <= 4.01 and yb <= 1.5
				local cf = p.CFrame
				local axis = math.abs(cf.UpVector.Y) > 0.9999 and (math.abs(cf.RightVector.X) > 0.9999 or math.abs(cf.RightVector.Z) > 0.9999)
				if flat and axis then
					if xb <= X_CUT + 0.05 then
						p:Destroy()
						dl += 1
					else
						local newLen = xb - X_CUT
						local alongX = math.abs(cf.RightVector.X) > 0.5
						local sz = p.Size
						p.Size = alongX and Vector3.new(newLen, sz.Y, sz.Z) or Vector3.new(sz.X, sz.Y, newLen)
						p.CFrame = CFrame.new(X_CUT + newLen / 2, cf.Position.Y, cf.Position.Z) * cf.Rotation
						s += 1
					end
				else
					skippedRot += 1
				end
			end
		end
		shortened += s
		deleted += dl
		perFolder[#perFolder + 1] = ("%s : %d raccourcie(s), %d retiree(s)"):format(path, s, dl)
	end
end
note(("[MAP009 02] coupure droite a x %d : %d piece(s) plate(s) raccourcie(s), %d retiree(s), %d non touchee(s) (tournees ou pas plates)."):format(X_CUT, shortened, deleted, skippedRot))
for _, l in perFolder do note("   " .. l) end

-- ---------------------------------------------------------------- controles
local before3010 = {}
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 0.95 then
		local xa, xb, ya, yb = aabb(d)
		if xa < X_CUT - 0.05 and yb < 1.6 and not d:IsDescendantOf(pilote.GAB_Magasin_Nord) and not d:IsDescendantOf(pilote.GAB_Magasin_Sud) then
			before3010[#before3010 + 1] = ("%s (x %.1f a %.1f)"):format(d:GetFullName():gsub("^Workspace%.", ""), xa, xb)
		end
	end
end
note(("   controle : %d piece(s) basse(s) (dessus a moins de 1,6) commence(nt) encore avant x %d %s"):format(#before3010, X_CUT, #before3010 > 0 and ("; premieres : " .. table.concat(before3010, " ; ", 1, math.min(6, #before3010))) or "(0 attendu, sauf maisons voisines et decor)"))
local nScript, nHl = 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
pilote:SetAttribute("MAP009_Z3_RETRAITS", true)
note(("[MAP009 02] fait : pilote %d -> %d pieces, descendants %d -> %d, scripts %d, Highlight %d (doivent etre 0)."):format(pBefore, countParts(pilote), nBefore, #pilote:GetDescendants(), nScript, nHl))
CS:SetWaypoint("map009_02 fin")
return fin()

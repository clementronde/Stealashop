--!nocheck
-- MAP-009, script 11 : les lutins et le pingouin de la zone 3 grandissent (troisieme passe, map-zones, 09/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES les scripts 05 a 10. Un second lancement ne fait rien (attribut MAP009_FIG_PLUS_GRANDS).
-- Retour de Clement (09/12, captures de la deuxieme passe) : « Trop petit pingouin et lutin ». Un joueur R15 fait environ 5 studs.
-- Ce que fait le script : dans _PROTO_ZONE3_NOEL/Figurants, agrandit les deux lutins (cible 4,5 studs de haut, aujourd'hui 3,2) et le pingouin (cible 4,0 ; aujourd'hui 2,4)
-- avec Model:ScaleTo. La hauteur reelle est mesuree au lancement (boite englobante des pieces visibles) et le facteur est calcule : aucune valeur codee en dur
-- hormis les deux cibles. Les pieds restent au sol : la hauteur du dessous du modele est relevee avant, puis le modele est replace pour que ce dessous ne bouge pas.
-- Controles apres agrandissement, par figurant (sinon retour a l'echelle d'origine, dit dans le compte rendu) : |z| >= 12, a plus de 53,5 + demi-largeur du centre des vitres (x 3195),
-- rien d'autre dans l'emprise agrandie, un sol sous les pieds, hauteur finale a 3 % de la cible.
-- Le passant et le vigile pirates (zone 2) ne sont pas touches. Aucun script, aucun Highlight.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_figurants_plus_grands (copie du dossier Figurants de la zone 3).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local DATE = "2026-12-09"
local WIN_X = 3195
local WIN_MARGIN = 53.5
local CIBLES = {
	{ motif = "NPC_Lutin", cible = 4.5 },
	{ motif = "NPC_Penguin", cible = 4.0 },
}
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 11] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
local figs = pilote and pilote:FindFirstChild("Figurants")
if not figs then
	note("[MAP009 11] ARRET : pas de dossier Figurants dans la zone 3 (scripts 06 et 07 non lances ?). Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_FIG_PLUS_GRANDS") then
	note("[MAP009 11] deja fait (attribut MAP009_FIG_PLUS_GRANDS) : rien a faire.")
	return fin()
end

-- boite englobante alignee sur le monde des pieces visibles (aucune hypothese sur l'orientation du modele)
local function aabb(m)
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	local n = 0
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 then
			local cf, s = d.CFrame, d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local p = cf:PointToWorldSpace(Vector3.new(sx * s.X, sy * s.Y, sz * s.Z))
						lo = Vector3.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y), math.min(lo.Z, p.Z))
						hi = Vector3.new(math.max(hi.X, p.X), math.max(hi.Y, p.Y), math.max(hi.Z, p.Z))
					end
				end
			end
			n += 1
		end
	end
	return lo, hi, n
end

local cibles = {}
for _, m in figs:GetChildren() do
	if m:IsA("Model") then
		for _, c in CIBLES do
			if string.find(m.Name, c.motif, 1, true) then cibles[#cibles + 1] = { m = m, cible = c.cible } end
		end
	end
end
if #cibles == 0 then
	note("[MAP009 11] ARRET : ni lutin ni pingouin trouves dans Figurants. Rien n'a ete touche.")
	return fin()
end

local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_11 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_figurants_plus_grands"
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = figs:Clone()
bk.Name = nm
bk.Parent = mb
note(("[MAP009 11] sauvegarde : MapBackups/%s (copie de Figurants de la zone 3, %d descendants)."):format(nm, #bk:GetDescendants()))

local nOk, nRevert = 0, 0
for _, t in cibles do
	local m = t.m
	local lo0, hi0, np = aabb(m)
	local h0 = hi0.Y - lo0.Y
	if np == 0 or h0 < 0.5 then
		note(("   %s : hauteur illisible (%d piece(s) visible(s), %.2f) : PAS TOUCHE."):format(m.Name, np, h0))
		nRevert += 1
		continue
	end
	local s0 = m:GetScale()
	local facteur = t.cible / h0
	local pivot0 = m:GetPivot()
	m:ScaleTo(s0 * facteur)
	-- pieds au sol : le dessous du modele revient a sa hauteur d'origine
	local lo1, hi1 = aabb(m)
	local dy = lo0.Y - lo1.Y
	if math.abs(dy) > 1e-4 then m:PivotTo(m:GetPivot() + Vector3.new(0, dy, 0)) end
	local lo, hi = aabb(m)
	local h1 = hi.Y - lo.Y
	local cx, cz = (lo.X + hi.X) / 2, (lo.Z + hi.Z) / 2
	local ex, ez = (hi.X - lo.X) / 2, (hi.Z - lo.Z) / 2
	local problemes = {}
	if math.abs(h1 - t.cible) > t.cible * 0.03 then problemes[#problemes + 1] = ("hauteur finale %.2f pour une cible de %.2f"):format(h1, t.cible) end
	if math.abs(lo.Y - lo0.Y) > 0.02 then problemes[#problemes + 1] = ("pieds decales de %.3f"):format(lo.Y - lo0.Y) end
	if math.abs(cz) - ez < 12 then problemes[#problemes + 1] = "dans la voie |z| < 12" end
	if math.abs(cx - WIN_X) < WIN_MARGIN + ex then problemes[#problemes + 1] = "dans le couloir des vitres (x 3195)" end
	-- sol sous les pieds
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { m }
	local g = workspace:Raycast(Vector3.new(cx, lo.Y + 3, cz), Vector3.new(0, -8, 0), rp)
	local ecartSol = g and (lo.Y - g.Position.Y) or nil
	if not g then problemes[#problemes + 1] = "aucun sol sous les pieds"
	elseif math.abs(ecartSol) > 0.25 then problemes[#problemes + 1] = ("pieds a %.2f du sol"):format(ecartSol) end
	-- rien d'autre dans l'emprise agrandie (le dessous est remonte de 0,25 pour ne pas toucher le sol)
	local ovp = OverlapParams.new()
	ovp.FilterType = Enum.RaycastFilterType.Exclude
	ovp.FilterDescendantsInstances = { m }
	local ys0, ys1 = lo.Y + 0.25, hi.Y
	local hits = workspace:GetPartBoundsInBox(CFrame.new(cx, (ys0 + ys1) / 2, cz), Vector3.new(2 * ex - 0.2, ys1 - ys0, 2 * ez - 0.2), ovp)
	local gens = {}
	for _, p in hits do
		if p.Transparency < 0.95 then gens[#gens + 1] = p:GetFullName() end
	end
	if #gens > 0 then problemes[#problemes + 1] = ("%d piece(s) dans l'emprise (ex. %s)"):format(#gens, gens[1]) end
	if #problemes > 0 then
		m:ScaleTo(s0)
		m:PivotTo(pivot0)
		nRevert += 1
		note(("   %s : NON AGRANDI (remis a l'echelle %.3f) : %s."):format(m.Name, s0, table.concat(problemes, " ; ")))
	else
		m:SetAttribute("MAP009_Facteur", facteur)
		nOk += 1
		note(("   %s : %.2f -> %.2f de haut (facteur %.3f, echelle %.3f -> %.3f) ; emprise %.2f x %.2f ; centre x %.1f z %.1f ; pieds a %.3f du sol ; 0 piece dans l'emprise."):format(
			m.Name, h0, h1, facteur, s0, m:GetScale(), 2 * ex, 2 * ez, cx, cz, ecartSol or 0))
	end
end
if nOk > 0 then pilote:SetAttribute("MAP009_FIG_PLUS_GRANDS", true) end   -- rien d'agrandi : pas d'attribut, on peut relancer
note(("[MAP009 11] fait : %d figurant(s) agrandi(s), %d non touche(s). Le passant et le vigile pirates (zone 2) n'ont pas bouge. A porter au LAB (texte de liaison de MAP-009)."):format(nOk, nRevert))
if nRevert > 0 then note("   ECART : au moins un figurant n'a pas ete agrandi, voir ci-dessus.") end
local nScript, nHl = 0, 0
for _, d in figs:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("   controles : scripts %d, Highlight %d dans Figurants (0 attendu)."):format(nScript, nHl))
CS:SetWaypoint("map009_11 fin")
return fin()

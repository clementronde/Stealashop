-- 12 (MAP-019, 10/12) : les 2 chevauchements laisses par la repasse 07 du lot v2065.
--   a. Canyon_Angle_NO_D <> Cycas_A : le grand cycas de la grappe A est ecarte du canyon sur l'axe le plus court
--      (penetration + MARGE), en restant dans sa grappe (x <= 1146, z >= 104). Sinon : A LA MAIN.
--   b. Canyon_Devant_NO_B <> GAB_Magasin_Nord : le module de devant glisse vers l'ouest jusqu'a MARGE du magasin,
--      seulement s'il reste accole a l'angle (aucun trou dans le mur). Sinon : A LA MAIN (on ne retaille pas un maillage).
-- Rien d'autre n'est touche. Relancer zone4_07 apres : attendu 0 chevauchement de maillages pour ces 2 paires.
local MARGE = 2
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("[Z4 12] ARRET : pilote absent. Rien n'a ete touche.")
	return fin()
end
local function trouve(nom)
	local m = pilote:FindFirstChild(nom, true)
	if m and (m:IsA("Model") or m:IsA("BasePart")) then return m end
	return nil
end
local function boite(m)
	if m:IsA("BasePart") then
		local b = bounds(m)
		return Vector3.new(b[1], b[3], b[5]), Vector3.new(b[2], b[4], b[6])
	end
	return aabbOf(meshParts(m))
end
local function recouvre(aMn, aMx, bMn, bMx)
	return Vector3.new(
		math.min(aMx.X, bMx.X) - math.max(aMn.X, bMn.X),
		math.min(aMx.Y, bMx.Y) - math.max(aMn.Y, bMn.Y),
		math.min(aMx.Z, bMx.Z) - math.max(aMn.Z, bMn.Z))
end
local function txt(v) return ("x %.1f y %.1f z %.1f"):format(v.X, v.Y, v.Z) end

local angle, cycas = trouve("Canyon_Angle_NO_D"), trouve("Cycas_A")
local devant, gab = trouve("Canyon_Devant_NO_B"), trouve("GAB_Magasin_Nord")
local manque = {}
for nom, v in { Canyon_Angle_NO_D = angle, Cycas_A = cycas, Canyon_Devant_NO_B = devant, GAB_Magasin_Nord = gab } do
	if not v then manque[#manque + 1] = nom end
end
if #manque > 0 then
	note("[Z4 12] ARRET : introuvable(s) dans le pilote : " .. table.concat(manque, ", ") .. ". Rien n'a ete touche.")
	return fin()
end

local actions = {}
-- a. cycas
do
	local aMn, aMx = boite(angle)
	local cMn, cMx = boite(cycas)
	local o = recouvre(aMn, aMx, cMn, cMx)
	note(("a. Canyon_Angle_NO_D %s -> %s ; Cycas_A %s -> %s ; recouvrement %s."):format(txt(aMn), txt(aMx), txt(cMn), txt(cMx), txt(o)))
	if o.X <= 0 or o.Y <= 0 or o.Z <= 0 then
		note("   plus de recouvrement : rien a faire.")
	else
		-- deplacement candidat sur x et sur z, dans le sens qui eloigne le cycas du centre du canyon
		local cc, ac = (cMn + cMx) / 2, (aMn + aMx) / 2
		local cands = {}
		local sx = (cc.X >= ac.X) and 1 or -1
		local sz = (cc.Z >= ac.Z) and 1 or -1
		cands[#cands + 1] = Vector3.new(sx * (o.X + MARGE), 0, 0)
		cands[#cands + 1] = Vector3.new(0, 0, sz * (o.Z + MARGE))
		table.sort(cands, function(p, q) return p.Magnitude < q.Magnitude end)
		-- 10/12 (2e passage) : la regle de grappe se juge sur le CENTRE DE LA BOITE (point de pose 1056, 120 dans body_04),
		-- pas sur le pivot du maillage, qui est ailleurs : c'est ce qui donnait A LA MAIN au 1er passage.
		local ok
		for _, d in cands do
			local c = cc + d
			if c.X <= 1146 and c.Z >= 104 then ok = d break end
		end
		if ok then
			note(("   Cycas_A deplace de %s (centre de la boite -> %s)."):format(txt(ok), txt(cc + ok)))
			actions[#actions + 1] = function() cycas:PivotTo(cycas:GetPivot() + ok) end
		else
			note(("   A LA MAIN : ecarter Cycas_A de %.1f (x) ou %.1f (z) le sortirait de sa grappe (centre x <= 1146, z >= 104 ; centre actuel %s)."):format(o.X + MARGE, o.Z + MARGE, txt(cc)))
		end
	end
end
-- b. module de devant
do
	local dMn, dMx = boite(devant)
	local gMn, gMx = boite(gab)
	local aMn, aMx = boite(angle)
	local o = recouvre(dMn, dMx, gMn, gMx)
	note(("b. Canyon_Devant_NO_B %s -> %s ; GAB_Magasin_Nord %s -> %s ; recouvrement %s."):format(txt(dMn), txt(dMx), txt(gMn), txt(gMx), txt(o)))
	if o.X <= 0 or o.Y <= 0 or o.Z <= 0 then
		note("   plus de recouvrement : rien a faire.")
	else
		local recul = dMx.X - (gMn.X - MARGE)            -- glissement vers l'ouest pour finir a MARGE du magasin
		local accole = aMx.X - dMn.X                     -- longueur deja dans l'angle : on peut glisser jusqu'a la
		note(("   glissement vers l'ouest necessaire : %.1f ; recouvrement avec l'angle disponible : %.1f."):format(recul, accole))
		-- le module part du bout de l'angle (x0 = fin de l'angle) : en glissant vers l'ouest il passe derriere l'angle, au meme z,
		-- donc le mur reste continu ; son bout est s'arrete a MARGE du magasin (que le Mammouth recouvre).
		if recul <= 0 then
			note("   rien a faire.")
		elseif dMn.X - recul < X0 then
			note(("   A LA MAIN : le module sortirait de la zone a l'ouest (x %.1f < %d)."):format(dMn.X - recul, X0))
		else
			note(("   Canyon_Devant_NO_B glisse de %.1f vers l'ouest (bord est a x %.1f)."):format(recul, dMx.X - recul))
			actions[#actions + 1] = function() devant:PivotTo(devant:GetPivot() - Vector3.new(recul, 0, 0)) end
		end
	end
end

-- c. (10/12, 2e passage) le module de devant, glisse derriere l'angle, a sa face avant dans le meme plan que celle de l'angle
--    sur la longueur du recouvrement (21,7) : risque de z-fighting. On le recule de RECUL_Z (vers le fond, loin de la rue).
local RECUL_Z = 0.6
do
	local dMn, dMx = boite(devant)
	local aMn, aMx = boite(angle)
	local rx = math.min(dMx.X, aMx.X) - math.max(dMn.X, aMn.X)
	-- cote nord : la rue est en z = 0, la face avant d'un mur nord est son z le plus petit
	local dz = math.abs(dMn.Z - aMn.Z)
	note(("c. Canyon_Devant_NO_B et Canyon_Angle_NO_D : recouvrement en x %.1f ; faces avant a z %.2f et %.2f."):format(rx, dMn.Z, aMn.Z))
	if rx > 0.5 and dz < 0.3 then
		note(("   faces avant dans le meme plan : le module recule de %.1f vers le fond (z + %.1f)."):format(RECUL_Z, RECUL_Z))
		actions[#actions + 1] = function() devant:PivotTo(devant:GetPivot() + Vector3.new(0, 0, RECUL_Z)) end
	else
		note("   rien a faire.")
	end
end

if DRY_RUN then
	note(("[Z4 12] DRY_RUN termine : %d deplacement(s) prevu(s), rien n'a ete ecrit."):format(#actions))
	return fin()
end
if #actions == 0 then
	note("[Z4 12] rien a ecrire.")
	return fin()
end
local nm = backup(pilote)
note("   sauvegarde : MapBackups/" .. nm)
local rec = CS:TryBeginRecording("Z4_12_chevauchements")
for _, f in actions do f() end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[Z4 12] %d deplacement(s) ecrit(s). Relancer zone4_07 : ces 2 paires ne doivent plus sortir au point 12."):format(#actions))
return fin()

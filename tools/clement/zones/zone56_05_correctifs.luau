--!nocheck
-- zone56_05 : deux CORRECTIFS apres le lot du 10/12 au soir (DEV v2139) et la revue de DA des captures z5 et z6 v2.
--   A. OLYMPUS (zone 6) : zone6_04 n'a trouve aucun mur (FindFirstChild("Facade", true) tombait sur un autre dossier). Ici : toutes les pieces Marble du magasin
--      STORE_Z6_Olympus hors contrat, hors Interieur et Collision_Coque, hors colonnes :
--        - murs de facade (nom Mur_*, plus de 6 studs) : pierre ocre #CDB48A, Limestone ;
--        - autres pieces Marble (corniches, architraves...) et pieces Marble du temple Olympus_* de zone6_03 (hors colonnes, deja blanches) : Limestone, couleur gardee
--          (la DA trouve le marbre mouchete trop bruite).
--   B. UFO MART : vue du trottoir, la soucoupe-auvent cache l'enseigne du toit. On ajoute un PANNEAU-SYMBOLE (sans lettre) de 16 x 5, debout sur l'avant du rebord
--      de la soucoupe (face a |z| 68 ; le rebord va de |z| 66,4 a 72,6 et le porte sur toute sa largeur), face a la rue, sans toucher a l'enseigne du toit ni au contrat.
--      Rien devant lui vu de la rue (le rebord est dessous) ; le dome est deja cache par le pont vu d'en bas ; bas du panneau 0,05 au-dessus du rebord (pas de face coplanaire).
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. A : Z605_OrigColor / Z605_OrigMat ; B : dossier Map/Zone_5/Retouches_05. Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local map = workspace:FindFirstChild("Map")
local z5 = map and map:FindFirstChild("Zone_5")
local z6 = map and map:FindFirstChild("Zone_6")
if not (z5 and z6) then note("! Map/Zone_5 ou Map/Zone_6 absent"); return fin() end

local PROT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, GuardSpawn = true, Interieur = true, Collision_Coque = true, Floor = true }
local function protege(p, top)
	local a = p
	while a and a ~= top do
		if PROT[a.Name] or a.Name:match("^Shard_") or a.Name:match("^ShelfSlot_") or #CS:GetTags(a) > 0 then return true end
		a = a.Parent
	end
	return false
end

local rec = (not DRY_RUN) and CH:TryBeginRecording("zone56_05 " .. MODE) or nil
local function finRec() if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end end

if MODE == "RESTAURER" then
	local n = 0
	for _, p in z6:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Z605_OrigColor") then
			if not DRY_RUN then
				p.Color = p:GetAttribute("Z605_OrigColor"); p.Material = Enum.Material[p:GetAttribute("Z605_OrigMat")]
				p:SetAttribute("Z605_OrigColor", nil); p:SetAttribute("Z605_OrigMat", nil)
			end
			n += 1
		end
	end
	local f = z5:FindFirstChild("Retouches_05")
	if f and not DRY_RUN then f:Destroy() end
	finRec()
	note(("RESTAURER%s : %d piece(s) d'Olympus remises, panneau UFO Mart %s."):format(DRY_RUN and " (a sec)" or "", n, f and "retire" or "absent"))
	return fin()
end

-- A. OLYMPUS
local oly = z6:FindFirstChild("STORE_Z6_Olympus", true)
local todo, nMur, nLisse, noms = {}, 0, 0, {}
if not oly then note("! STORE_Z6_Olympus introuvable")
else
	for _, p in oly:GetDescendants() do
		if p:IsA("BasePart") and p.Material == Enum.Material.Marble and not protege(p, oly) and not p.Name:match("Colonne") and p.Transparency < 0.5 then
			if p.Name:match("^Mur_") and math.max(p.Size.X, p.Size.Y, p.Size.Z) > 6 then
				todo[#todo + 1] = { p, Color3.fromHex("#CDB48A") }; nMur += 1
				if #noms < 8 then noms[#noms + 1] = p.Name end
			else
				todo[#todo + 1] = { p, p.Color }; nLisse += 1
			end
		end
	end
end
local nT = 0
for _, p in z6:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Olympus_") and not p.Name:match("Colonne") and p.Material == Enum.Material.Marble then
		todo[#todo + 1] = { p, p.Color }; nT += 1
	end
end
note(("A. Olympus : %d mur(s) de facade en ocre (%s), %d autre(s) piece(s) Marble lissee(s), %d piece(s) du temple lissee(s)."):format(nMur, table.concat(noms, ", "), nLisse, nT))
if nMur == 0 then note("! aucun mur Mur_* en Marble dans STORE_Z6_Olympus : lister ses pieces Marble avant d'ecrire") end

-- B. UFO MART : panneau-symbole sur le pont de la soucoupe
local ufo = z5:FindFirstChild("STORE_Z5_UfoMart", true)
local pont, topR = nil, -math.huge -- pont = une piece du rebord (Auvent_Rebord*), topR = dessus du rebord
for _, p in z5:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Auvent_Rebord") then pont = pont or p; topR = math.max(topR, p.Position.Y + p.Size.Y / 2) end
end
local XC, ZF = 1693, 68.0 -- centre x, face avant du fond (|z|)
local YB = topR + 0.05
if not ufo then note("! STORE_Z5_UfoMart introuvable") end
if not pont then note("! pieces Auvent_Rebord de zone5_04 introuvables : zone5_04 est-il pose ?")
else
	local sg = pont.Position.Z > 0 and 1 or -1
	note(("B. rebord de la soucoupe : dessus a y %.2f, cote %s ; panneau de 16 x 5 de y %.2f a %.2f, face a |z| %.1f."):format(topR, sg > 0 and "Nord" or "Sud", YB, YB + 5, ZF))
	if sg < 0 then note("! la soucoupe est cote Sud : UFO Mart est attendu au Nord") end
	if topR < 42 or topR > 46 then note(("! dessus du rebord a %.2f (43,9 attendu)"):format(topR)) end
end
if z5:FindFirstChild("Retouches_05") then note("[DEJA] Retouches_05 existe : le panneau n'est pas refait.") end

if DRY_RUN then note(("A SEC : %d piece(s) d'Olympus seraient retouchees%s. Rien n'a change."):format(#todo, pont and ", 13 pieces de panneau posees" or "")); finRec(); return fin() end

for _, t in todo do
	local p = t[1]
	if p:GetAttribute("Z605_OrigColor") == nil then p:SetAttribute("Z605_OrigColor", p.Color); p:SetAttribute("Z605_OrigMat", p.Material.Name) end
	p.Color = t[2]; p.Material = Enum.Material.Limestone
end
local nP = 0
if pont and not z5:FindFirstChild("Retouches_05") then
	local sg = pont.Position.Z > 0 and 1 or -1
	local f = Instance.new("Folder"); f.Name = "Retouches_05"
	local function blk(nm, x0, x1, y0, y1, d0, d1, hex, mat) -- d = distance a la rue depuis la face avant (d0 < d1), vers le magasin
		local p = Instance.new("Part")
		p.Name = "UfoMart_Panneau_" .. nm; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		p.Size = Vector3.new(x1 - x0, y1 - y0, d1 - d0)
		p.CFrame = CFrame.new(XC + (x0 + x1) / 2, (y0 + y1) / 2, sg * (ZF + (d0 + d1) / 2))
		p.Color = Color3.fromHex(hex); p.Material = Enum.Material[mat]
		p.Parent = f; nP += 1
	end
	blk("Fond", -8, 8, YB, YB + 5, 0, 0.6, "#3A3552", "Metal")
	blk("Bande_Haut", -7.6, 7.6, YB + 2.75, YB + 4.6, -0.15, 0, "#5B4A8A", "SmoothPlastic")
	blk("Bande_Bas", -7.6, 7.6, YB + 0.4, YB + 2.25, -0.15, 0, "#D4D1CB", "SmoothPlastic")
	blk("Disque", -4, 4, YB + 3.0, YB + 3.9, -0.3, -0.15, "#D4D1CB", "SmoothPlastic")
	blk("Dome", -1.8, 1.8, YB + 3.9, YB + 4.5, -0.3, -0.15, "#8FD3DE", "SmoothPlastic")
	for i, u in { -2.6, 0, 2.6 } do blk("Feu" .. i, u - 0.45, u + 0.45, YB + 2.55, YB + 3.0, -0.3, -0.15, "#B8963E", "Metal") end
	for i, u in { -6, -3.6, -1.2, 1.2, 3.6, 6 } do blk("Carre" .. i, u - 0.7, u + 0.7, YB + 0.75, YB + 1.9, -0.3, -0.15, "#5B4A8A", "SmoothPlastic") end
	f.Parent = z5
end
finRec()
note(("ECRIT : %d piece(s) d'Olympus (Z605_OrigColor / Z605_OrigMat), %d piece(s) de panneau dans Zone_5/Retouches_05. RESTAURER remet tout."):format(#todo, nP))
return fin()

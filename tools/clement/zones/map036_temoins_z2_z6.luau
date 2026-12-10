--!nocheck
-- map036 : TEMOINS DES ZONES 2 A 6 (L-730, Cantin, 10/12 : personne ne photographie la casse hors de la zone 1, la police n'arrive jamais).
-- Contrat (L-730, WitnessService) : Map/Zone_<n>/Witnesses/NPC_Witness_Z<n>_0<k>, Model R15 NON ANCRE, dossier Animations (Idle, Walk, Look, CallPolice...),
-- aucun script, attribut WatchedStore = nom du magasin (NPCStore). Les circuits WitnessPaths sont deja poses.
-- Base : une copie de Map/Zone_1/Witnesses/NPC_Witness_Z1_02 (meme rig, meme Humanoid et Animator, MEMES objets Animation et AnimSaves, telephone
-- ACC_Temoin_Telephone garde) ; ses ACC_Z1_* sont retires et l'apparence est remixee au theme de la zone (rien de publie) :
--   Z2 port pirate   : accessoires et couleurs du figurant Zone_2/Figurants/PROTO_Passant_Pirate (deux tenues)
--   Z3 Noel          : couleurs des figurants NPC_Lutin_Rouge / NPC_Lutin_Vert + bonnet pointu de lutin a pompon
--   Z4 prehistoire   : cheveux, peau de bete et pagne de Guard_Z4 (SANS massue, sans torche : un civil, pas le vigile)
--   Z5 Espace        : casque, sac et gants de Guard_Z5 ; combinaison ORANGE ou BLEUE (le vigile est blanc)
--   Z6 Grece         : tunique blanche, couronne de laurier ; le 2e porte en plus la cape de Guard_Z6 recoloree en bleu (le vigile : cuirasse, casque, lance)
-- Accessoires des vigiles : copies (les modeles Assets/Guards ne sont pas touches), mises a l'echelle du temoin si le buste du vigile est plus grand.
-- Pose : chaque temoin sur le point WitnessPath_* du trottoir d'en face le plus proche du milieu de son magasin (comme en zone 1), tourne vers lui.
-- DRY_RUN = true : rien dans la Map ; les 10 temoins alignes dans Workspace/_PREVIEW_TEMOINS (y 900, plancher gris), ancres, pour la capture de DA,
--   et la liste des points de pose. Retirer le dossier apres la capture (MODE = "RESTAURER" le retire aussi).
-- DRY_RUN = false : pose dans Map/Zone_<n>/Witnesses (dossier cree s'il manque), attribut Map036 = true. MODE = "RESTAURER" detruit les seuls temoins
--   portant Map036 et les dossiers Witnesses vides que ce script a crees. Edit seulement, place DEV. Aucun Script, aucun Highlight, aucune lumiere.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local PREVIEW_AT = Vector3.new(0, 900, 0)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local Map = workspace:FindFirstChild("Map")
local nbad = 0
local function bad(s) nbad += 1; note("! " .. s) end
local rec = CH:TryBeginRecording("map036 " .. MODE)
local function finRec() if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end end

local old = workspace:FindFirstChild("_PREVIEW_TEMOINS")
if old then old:Destroy() end

if MODE == "RESTAURER" then
	local n = 0
	for z = 2, 6 do
		local w = Map and Map:FindFirstChild("Zone_" .. z) and Map["Zone_" .. z]:FindFirstChild("Witnesses")
		if w then
			for _, m in w:GetChildren() do if m:GetAttribute("Map036") then n += 1; if not DRY_RUN then m:Destroy() end end end
			if not DRY_RUN and w:GetAttribute("Map036") and #w:GetChildren() == 0 then w:Destroy() end
		end
	end
	finRec()
	note(("RESTAURER%s : %d temoin(s) de map036 retire(s), apercu retire."):format(DRY_RUN and " (a sec)" or "", n))
	return fin()
end

---------------------------------------------------------------------------------------------------------------------------------
local BASE = Map and Map:FindFirstChild("Zone_1") and Map.Zone_1:FindFirstChild("Witnesses") and Map.Zone_1.Witnesses:FindFirstChild("NPC_Witness_Z1_02")
if not BASE then bad("Map/Zone_1/Witnesses/NPC_Witness_Z1_02 absent : rien n'est fait"); finRec(); return fin() end
local GUARDS = game.ReplicatedStorage:FindFirstChild("Assets") and game.ReplicatedStorage.Assets:FindFirstChild("Guards")
local function find(path)
	local o = game
	for s in path:gmatch("[^/]+") do o = o and o:FindFirstChild(s) end
	return o
end

local PEAU = { Head = true }
local TORSE = { UpperTorso = true, LowerTorso = true }
local BRAS = { LeftUpperArm = true, LeftLowerArm = true, RightUpperArm = true, RightLowerArm = true }
local MAINS = { LeftHand = true, RightHand = true }
local JAMBES = { LeftUpperLeg = true, LeftLowerLeg = true, RightUpperLeg = true, RightLowerLeg = true }
local PIEDS = { LeftFoot = true, RightFoot = true }
local function couleurs(m, t) -- t = { peau=, torse=, bras=, mains=, jambes=, pieds= }
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local c = (PEAU[p.Name] and t.peau) or (TORSE[p.Name] and t.torse) or (BRAS[p.Name] and t.bras) or (MAINS[p.Name] and t.mains) or (JAMBES[p.Name] and t.jambes) or (PIEDS[p.Name] and t.pieds)
			if c then p.Color = Color3.fromHex(c) end
		end
	end
end
local function couleursDe(m, src) -- couleurs du corps copiees piece par piece depuis un autre R15
	for _, p in m:GetChildren() do
		local q = p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and src:FindFirstChild(p.Name)
		if q and q:IsA("BasePart") then p.Color = q.Color end
	end
end

-- accrocher un Accessory (Handle + Attachment de meme nom qu'une attache du corps), soudure faite a la main (Edit)
local function accrocher(m, acc)
	local h = acc:FindFirstChild("Handle")
	local ha = h and h:FindFirstChildOfClass("Attachment")
	if not ha then bad(m.Name .. " : " .. acc.Name .. " sans Handle/Attachment"); return end
	local ba
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") then local a = p:FindFirstChild(ha.Name); if a and a:IsA("Attachment") then ba = a; break end end
	end
	if not ba then bad(m.Name .. " : attache " .. ha.Name .. " introuvable pour " .. acc.Name); return end
	for _, w in h:GetChildren() do if w.Name == "AccessoryWeld" then w:Destroy() end end
	acc.Parent = m
	-- tout l'accessoire suit le Handle (hors Workspace, les soudures ne deplacent rien : on deplace chaque piece)
	local neuf = ba.WorldCFrame * ha.CFrame:Inverse()
	local delta = neuf * h.CFrame:Inverse()
	for _, d in acc:GetDescendants() do if d:IsA("BasePart") and d ~= h then d.CFrame = delta * d.CFrame end end
	h.CFrame = neuf
	local w = Instance.new("Weld")
	w.Name = "AccessoryWeld"; w.Part0 = h; w.Part1 = ba.Parent; w.C0 = ha.CFrame; w.C1 = ba.CFrame; w.Parent = h
	for _, d in acc:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = false; d.Massless = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end
	end
end

-- copie d'accessoires d'un modele source, mise a l'echelle du temoin (rapport des bustes)
local function copierAcc(m, src, noms, recolor)
	if not src then bad(m.Name .. " : modele source absent"); return end
	local tmp = src:Clone()
	for _, d in tmp:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
	local r = (m.UpperTorso.Size.Y / tmp.UpperTorso.Size.Y)
	if math.abs(r - 1) > 0.04 then tmp:ScaleTo(tmp:GetScale() * r) end
	for _, nom in noms do
		local a = tmp:FindFirstChild(nom)
		if a and a:IsA("Accessory") then
			a.Parent = nil
			if recolor and recolor[nom] then for _, d in a:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 then d.Color = Color3.fromHex(recolor[nom]) end end end
			accrocher(m, a)
		else bad(m.Name .. " : accessoire " .. nom .. " absent de " .. src.Name) end
	end
	tmp:Destroy()
end

-- accessoire construit : liste de pieces relatives a l'attache du corps (repere de l'attache : +Y haut, -Z avant)
local function construire(m, nom, attache, pieces)
	local acc = Instance.new("Accessory"); acc.Name = nom
	local h
	for i, s in pieces do
		local p = Instance.new("Part")
		p.Name = i == 1 and "Handle" or ("P" .. i)
		p.Shape = s.shape or Enum.PartType.Block
		p.Size = s.size
		p.Color = Color3.fromHex(s.color)
		p.Material = s.mat or Enum.Material.SmoothPlastic
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CastShadow = false
		p.CFrame = s.cf
		p.Parent = acc
		if i == 1 then h = p
		else local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p end
	end
	local a = Instance.new("Attachment"); a.Name = attache; a.CFrame = h.CFrame:Inverse(); a.Parent = h -- l'attache est a l'origine du repere
	accrocher(m, acc)
end
local CYL = CFrame.Angles(0, 0, math.rad(90)) -- cylindre Roblox : axe X -> vertical

local function bonnetLutin(m, rouge)
	local col = rouge and "#C82322" or "#126036"
	local p = { { size = Vector3.new(0.3, 1.36, 1.36), shape = Enum.PartType.Cylinder, color = "#FFF4D9", cf = CFrame.new(0, -0.05, 0) * CYL } }
	local d, y = { 1.2, 0.95, 0.7, 0.45, 0.24 }, 0.15
	for i, di in d do
		p[#p + 1] = { size = Vector3.new(0.42, di, di), shape = Enum.PartType.Cylinder, color = col, cf = CFrame.new(0, y, 0.06 * i) * CYL }
		y += 0.38
	end
	p[#p + 1] = { size = Vector3.new(0.34, 0.34, 0.34), shape = Enum.PartType.Ball, color = "#FFF4D9", cf = CFrame.new(0, y - 0.05, 0.36) }
	construire(m, "ACC_Z3_Bonnet", "HatAttachment", p)
end
local function laurier(m)
	local p = { { size = Vector3.new(0.12, 0.12, 0.12), color = "#5E8C3A", cf = CFrame.new(0, -0.32, 0) } } -- Handle (petit noeud au milieu, cache)
	for i = 0, 9 do
		local a = math.rad(i * 36 + 18)
		if i ~= 2 and i ~= 7 then -- ouvert sur l'avant
			p[#p + 1] = { size = Vector3.new(0.34, 0.12, 0.17), color = i % 2 == 0 and "#5E8C3A" or "#7BA34A", cf = CFrame.new(math.sin(a) * 0.66, -0.3, math.cos(a) * 0.66) * CFrame.Angles(0, a + math.rad(90), math.rad(15)) }
		end
	end
	construire(m, "ACC_Z6_Laurier", "HatAttachment", p)
end

local PLAN = {
	{ z = 2, id = "Z2_01", store = "STORE_Z2_NavireNord", f = function(m) local s = find("Workspace/Map/Zone_2/Figurants/PROTO_Passant_Pirate"); if s then couleursDe(m, s) end
		copierAcc(m, s, { "ACC_Pirate_Bandana", "ACC_Pirate_Barbe", "ACC_Pirate_Gilet", "ACC_Pirate_Ceinture", "ACC_Pirate_Mariniere" }) end },
	{ z = 2, id = "Z2_02", store = "STORE_Z2_NavireSud", f = function(m) local s = find("Workspace/Map/Zone_2/Figurants/PROTO_Passant_Pirate"); if s then couleursDe(m, s) end
		couleurs(m, { peau = "#B97A50", jambes = "#3A4E7A" })
		copierAcc(m, s, { "ACC_Pirate_Bandana", "ACC_Pirate_Ceinture", "ACC_Pirate_Mariniere" }, { ACC_Pirate_Bandana = "#2F6FD0" }) end },
	{ z = 3, id = "Z3_01", store = "STORE_Z3_MagasinNord", f = function(m) local s = find("Workspace/Map/Zone_3/Figurants/NPC_Lutin_Rouge"); if s then couleursDe(m, s) else bad("NPC_Lutin_Rouge absent") end; bonnetLutin(m, true) end },
	{ z = 3, id = "Z3_02", store = "STORE_Z3_MagasinSud", f = function(m) local s = find("Workspace/Map/Zone_3/Figurants/NPC_Lutin_Vert"); if s then couleursDe(m, s) else bad("NPC_Lutin_Vert absent") end; bonnetLutin(m, false) end },
	{ z = 4, id = "Z4_01", store = "STORE_Z4_MammothMart", f = function(m) couleurs(m, { peau = "#C48A5C", torse = "#C48A5C", bras = "#C48A5C", mains = "#C48A5C", jambes = "#C48A5C", pieds = "#8A5A36" })
		copierAcc(m, GUARDS and GUARDS:FindFirstChild("Guard_Z4"), { "ACC_Z4_Cheveux", "ACC_Z4_Peau", "ACC_Z4_Pagne" }) end },
	{ z = 4, id = "Z4_02", store = "STORE_Z4_RexCo", f = function(m) couleurs(m, { peau = "#A8704A", torse = "#A8704A", bras = "#A8704A", mains = "#A8704A", jambes = "#A8704A", pieds = "#6E4528" })
		copierAcc(m, GUARDS and GUARDS:FindFirstChild("Guard_Z4"), { "ACC_Z4_Cheveux", "ACC_Z4_Pagne" }, { ACC_Z4_Pagne = "#7A5A3A" }) end },
	{ z = 5, id = "Z5_01", store = "STORE_Z5_UfoMart", f = function(m) couleurs(m, { peau = "#F1C9A5", torse = "#E8742E", bras = "#E8742E", mains = "#EDEDED", jambes = "#E8742E", pieds = "#3A3A40" })
		copierAcc(m, GUARDS and GUARDS:FindFirstChild("Guard_Z5"), { "ACC_Z5_Casque", "ACC_Z5_Sac", "ACC_Z5_GantGauche" }) end },
	{ z = 5, id = "Z5_02", store = "STORE_Z5_Lab51", f = function(m) couleurs(m, { peau = "#C68E62", torse = "#2F6FD0", bras = "#2F6FD0", mains = "#EDEDED", jambes = "#2F6FD0", pieds = "#3A3A40" })
		copierAcc(m, GUARDS and GUARDS:FindFirstChild("Guard_Z5"), { "ACC_Z5_Casque", "ACC_Z5_GantGauche" }) end },
	{ z = 6, id = "Z6_01", store = "STORE_Z6_Olympus", f = function(m) couleurs(m, { peau = "#E0B48A", torse = "#F2EEE4", bras = "#E0B48A", mains = "#E0B48A", jambes = "#E0B48A", pieds = "#8A5A36" })
		m.LeftUpperLeg.Color = Color3.fromHex("#F2EEE4"); m.RightUpperLeg.Color = Color3.fromHex("#F2EEE4"); laurier(m) end },
	{ z = 6, id = "Z6_02", store = "STORE_Z6_Sparte", f = function(m) couleurs(m, { peau = "#C99A6E", torse = "#F2EEE4", bras = "#C99A6E", mains = "#C99A6E", jambes = "#C99A6E", pieds = "#8A5A36" })
		m.LeftUpperLeg.Color = Color3.fromHex("#F2EEE4"); m.RightUpperLeg.Color = Color3.fromHex("#F2EEE4"); laurier(m)
		copierAcc(m, GUARDS and GUARDS:FindFirstChild("Guard_Z6"), { "ACC_Z6_Cape" }, { ACC_Z6_Cape = "#2F5FA8" }) end },
}

-- magasins par nom (NPCStore dans Workspace)
local stores = {}
for _, s in CS:GetTagged("NPCStore") do if s:IsDescendantOf(workspace) then stores[s.Name] = s end end

-- point de pose : WitnessPath_* du trottoir d'en face le plus proche du milieu du magasin
local function pointDePose(z, st)
	local Z = Map:FindFirstChild("Zone_" .. z)
	local wp = Z and Z:FindFirstChild("WitnessPaths")
	if not wp then return nil, "WitnessPaths absent" end
	local cf = st:FindFirstChild("Bounds") and st.Bounds.CFrame or st:GetBoundingBox()
	local best, bd
	for _, a in wp:GetDescendants() do
		if a:IsA("Attachment") and a.Name:match("^WitnessPath_") then
			local p = a.WorldPosition
			if (p.Z * cf.Position.Z) < 0 then -- trottoir d'en face
				local d = math.abs(p.X - cf.Position.X)
				if not bd or d < bd then best, bd = p, d end
			end
		end
	end
	if not best then return nil, "aucun point WitnessPath_ sur le trottoir d'en face" end
	return CFrame.lookAt(best, Vector3.new(best.X, best.Y, cf.Position.Z)), nil
end

local prev
if DRY_RUN then
	prev = Instance.new("Folder"); prev.Name = "_PREVIEW_TEMOINS"; prev.Parent = workspace
	local sol = Instance.new("Part"); sol.Name = "Plancher"; sol.Anchored = true; sol.Size = Vector3.new(70, 1, 14); sol.Color = Color3.fromHex("#8A8F98")
	sol.CFrame = CFrame.new(PREVIEW_AT + Vector3.new(27, -0.5, 0)); sol.Parent = prev
end

local poses = 0
for i, e in PLAN do
	local nom = "NPC_Witness_" .. e.id
	local st = stores[e.store]
	if not st then bad(nom .. " : magasin " .. e.store .. " introuvable (NPCStore)") end
	local Z = Map:FindFirstChild("Zone_" .. e.z)
	local W = Z and Z:FindFirstChild("Witnesses")
	if W and W:FindFirstChild(nom) then note(("[DEJA] %s existe deja dans Zone_%d/Witnesses : garde tel quel."):format(nom, e.z)); continue end
	local m = BASE:Clone()
	m.Name = nom
	for _, c in m:GetChildren() do if c:IsA("Accessory") and c.Name:match("^ACC_Z1_") then c:Destroy() end end
	for _, d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
	m:SetAttribute("WatchedStore", e.store)
	m:SetAttribute("Map036", true)
	e.f(m)
	local nAcc = 0; for _, c in m:GetChildren() do if c:IsA("Accessory") then nAcc += 1 end end
	local anims = {}; local af = m:FindFirstChild("Animations"); if af then for _, a in af:GetChildren() do anims[#anims + 1] = a.Name end end
	table.sort(anims)
	local cible, err
	if st then cible, err = pointDePose(e.z, st) end
	if st and not cible then bad(nom .. " : " .. err) end
	if DRY_RUN then
		for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Name == "HumanoidRootPart" then p.Anchored = true end end
		m:PivotTo(CFrame.new(PREVIEW_AT + Vector3.new((i - 1) * 6, 3, 0))) -- face vers -Z, vers la camera
		local cf, s = m:GetBoundingBox(); m:PivotTo(m:GetPivot() + Vector3.new(0, PREVIEW_AT.Y - (cf.Y - s.Y / 2), 0))
		m.Parent = prev
	else
		if not W then W = Instance.new("Folder"); W.Name = "Witnesses"; W:SetAttribute("Map036", true); W.Parent = Z end
		m:PivotTo(cible or m:GetPivot())
		-- les points WitnessPath_ sont a y 3 : le sol est trouve par un rayon vers le bas (temoins, circuits et personnages exclus)
		local sol = cible and cible.Y or 0
		if cible then
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
			local ex = { m }
			for zi = 1, 6 do local zz = Map:FindFirstChild("Zone_" .. zi); for _, n in { "Witnesses", "WitnessPaths" } do local f = zz and zz:FindFirstChild(n); if f then ex[#ex + 1] = f end end end
			rp.FilterDescendantsInstances = ex
			local r = workspace:Raycast(cible.Position + Vector3.new(0, 2, 0), Vector3.new(0, -30, 0), rp)
			if r then sol = r.Position.Y else bad(nom .. " : pas de sol sous le point de pose") end
		end
		local cf, s = m:GetBoundingBox(); m:PivotTo(m:GetPivot() + Vector3.new(0, sol - (cf.Y - s.Y / 2) + 0.05, 0))
		m.Parent = W
		poses += 1
	end
	note(("%s : WatchedStore %s, %d accessoire(s), animations {%s}, pose %s"):format(nom, e.store, nAcc, table.concat(anims, ","),
		cible and ("(%.0f, %.1f, %.0f) face au magasin"):format(cible.X, cible.Y, cible.Z) or "?"))
	if #anims < 4 then bad(nom .. " : dossier Animations incomplet") end
end
finRec()
note(("%s : %d temoin(s) pose(s), %d probleme(s)."):format(DRY_RUN and "A SEC (apercu dans Workspace/_PREVIEW_TEMOINS, rien dans la Map)" or "ECRIT", poses, nbad))
if DRY_RUN then note(("Capture DA de l'apercu : camera (%.0f, %.0f, %.0f) vers (%.0f, %.0f, %.0f). Puis MODE RESTAURER ou relancer pour retirer l'apercu."):format(
	PREVIEW_AT.X + 27, PREVIEW_AT.Y + 4, PREVIEW_AT.Z - 26, PREVIEW_AT.X + 27, PREVIEW_AT.Y + 2.8, PREVIEW_AT.Z)) end
return fin()

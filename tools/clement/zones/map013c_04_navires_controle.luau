--!nocheck
-- MAP-013 (10/12), script 04 : CONTROLE (lecture seule, n'ecrit rien, pas de sauvegarde) des deux navires de la zone 2 apres les scripts 01, 02 et 03.
-- A lancer en Edit dans le DEV, sans Play. Se lance aussi avant (pour avoir l'etat de depart : la vitre mesurera 22,85 et le contrat dira ce qui manque).
-- Ce qu'il mesure :
--   1. contrat de noms de chaque navire (Models.luau) : Window 77 x 34 a y 1,0 -> 35,0, WindowFractured (>= 30 morceaux, tous dans la vitre), Shutter (Model 77 x 34 x 0,5, bas a
--      y 35,0), Door, Bounds, ShelfSlot_01 a _10, GuardSpawn, SignPart, InfoPoint, ReqSignPoint ; tag NPCStore et attribut Zone ; un seul objet par nom ;
--   2. « rien devant la vitre » : la boite de 12 studs devant le verre (largeur de la vitre, y 1,2 a 34,8) : liste de toute piece visible qui y entre, hors boites des
--      maillages de la coque (ENV_Z2_Navire_*, qui entourent le tunnel) ; objectif 0 ;
--   3. 315 rayons (21 x 15) de 60 studs en avant, perpendiculaires, vers l'ouverture libre de la vitre (x +-37,5 ; y 2,0 a 33,8). DEUX comptes :
--      (A) tout ce qui est visible arrete le rayon (methode de MAP-014 : c'est ce qui donnait 212 sur 315) ;
--      (B) les maillages de la coque (CollisionFidelity Box : leur boite pleine arrete les rayons alors que le vrai tunnel est libre, mesure par Blender : 0 sur 315) sont
--          ignores. L'objectif est 0 pour (B) ; (A) est donne en information avec la liste des pieces et leur CollisionFidelity ;
--   4. comptes de pieces (navire, pieces neuves de MAP-013c), scripts, Highlight, lumieres ; hauteur de chaque piece neuve au-dessus de la rue ;
--   5. ContractChecker (require(...).Start() lu par LogService.MessageOut) : lignes rouges et orange recopiees.
-- Les rayons arretes par autre chose que la coque (sable, ponton, ballon, filet...) sont de VRAIS obstacles devant la vitre : ils sont nommes.
local DEV_PLACE_ID = 131580149465482
local ETAPE = "map013_04_controle"
local PIVOT_Y, PIVOT_D = 18.0, 1.295
local NX, NY = 21, 15

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local nOk, nEchec = 0, 0
local function check(cond, msg)
	if cond then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return cond
end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP013C %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d)."):format(ETAPE, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CollectionService = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local ServerScriptService = game:GetService("ServerScriptService")
note(("[MAP013C %s] controle des navires (lecture seule)"):format(ETAPE))

local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end
local SHIPS = { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud" }

local function count(ship, name)
	local c = 0
	for _, d in ship:GetDescendants() do if d.Name == name then c += 1 end end
	return c
end
local function halfY(p)
	local c, s = p.CFrame, p.Size
	return (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2
end
local function isHull(p) return string.find(p.Name, "^ENV_Z2_Navire_") ~= nil end

for _, n in SHIPS do
	local ship = map:FindFirstChild(n, true)
	if not check(ship ~= nil, n .. " : trouve") then continue end
	note("--- " .. n)
	-- 1. contrat
	local manque = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart", "InfoPoint", "ReqSignPoint" } do
		local c = count(ship, nm)
		if c ~= 1 then manque[#manque + 1] = ("%s x%d"):format(nm, c) end
	end
	local slots = 0
	for i = 1, 10 do if ship:FindFirstChild(("ShelfSlot_%02d"):format(i), true) then slots += 1 end end
	if slots < 10 then manque[#manque + 1] = ("ShelfSlot %d/10"):format(slots) end
	local wf = ship:FindFirstChild("WindowFractured", true)
	local shards = 0
	if wf then for _, c in wf:GetChildren() do if string.match(c.Name, "^Shard_%d%d$") then shards += 1 end end end
	if shards < 30 then manque[#manque + 1] = ("morceaux %d < 30"):format(shards) end
	if not (CollectionService:HasTag(ship, "NPCStore") and type(ship:GetAttribute("Zone")) == "number") then manque[#manque + 1] = "tag NPCStore / attribut Zone" end
	check(#manque == 0, ("%s : contrat de noms%s"):format(n, #manque > 0 and (" : " .. table.concat(manque, ", ")) or (" complet (36 morceaux : %d)"):format(shards)))

	local win = ship:FindFirstChild("Window", true)
	local appui = ship:FindFirstChild("Mur_Devant_Appui", true)
	local sh = ship:FindFirstChild("Shutter", true)
	if not (win and win:IsA("BasePart") and appui) then check(false, n .. " : Window ou Mur_Devant_Appui absent, controles suivants impossibles"); continue end
	local s = (appui.Position.Z > 0) and 1 or -1
	local P = CFrame.new(appui.Position.X, PIVOT_Y, appui.Position.Z - s * PIVOT_D) * CFrame.Angles(0, s > 0 and 0 or math.pi, 0)
	local lo, hi = win.Position.Y - win.Size.Y / 2, win.Position.Y + win.Size.Y / 2
	check(math.abs(win.Size.X - 77) < 0.05 and math.abs(win.Size.Y - 34) < 0.05 and math.abs(lo - 1.0) < 0.05,
		("%s : Window %.2f x %.2f, de y %.2f a %.2f, epaisseur %.2f (attendu 77 x 34, 1,0 a 35,0)"):format(n, win.Size.X, win.Size.Y, lo, hi, win.Size.Z))
	if wf then
		local mn, mx = math.huge, -math.huge
		for _, c in wf:GetChildren() do
			if c:IsA("BasePart") then
				mn = math.min(mn, c.Position.Y - halfY(c)); mx = math.max(mx, c.Position.Y + halfY(c))
			end
		end
		check(mn >= lo - 0.6 and mx <= hi + 0.6, ("%s : morceaux de y %.2f a %.2f, dans la vitre (%.2f a %.2f, marge 0,6)"):format(n, mn, mx, lo, hi))
	end
	if sh and sh:IsA("Model") then
		local bcf, bsz = sh:GetBoundingBox()
		check(math.abs(bsz.Y - 34) < 0.05 and math.abs((bcf.Position.Y - bsz.Y / 2) - hi) < 0.05,
			("%s : Shutter %.2f x %.2f x %.2f, bas a y %.2f (haut de la vitre %.2f)"):format(n, bsz.X, bsz.Y, bsz.Z, bcf.Position.Y - bsz.Y / 2, hi))
	else
		check(false, n .. " : Shutter absent ou pas un Model")
	end
	check(count(ship, "Rideau_Cache") == 0, n .. " : plus de Rideau_Cache")

	-- 2. boite de 12 studs devant le verre
	local front = PIVOT_D - win.Size.Z / 2
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	local exclus = { win }
	if wf then exclus[#exclus + 1] = wf end
	op.FilterDescendantsInstances = exclus
	local boxSize = Vector3.new(win.Size.X, win.Size.Y - 0.8, 12)
	local boxPos = Vector3.new(0, win.Position.Y - PIVOT_Y, 0)
	local boxCF = P * CFrame.new(boxPos.X, boxPos.Y, front - 6)
	local gens, coque = {}, 0
	for _, h in workspace:GetPartBoundsInBox(boxCF, boxSize, op) do
		if isHull(h) then
			coque += 1
		elseif h.Transparency < 0.95 then
			gens[#gens + 1] = h:GetFullName()
		end
	end
	check(#gens == 0, ("%s : 0 piece visible dans les 12 studs devant la vitre (%d trouvee(s)%s) ; %d boite(s) de maillages de coque entourent le tunnel (normal)"):format(
		n, #gens, #gens > 0 and (" : " .. table.concat(gens, ", ", 1, math.min(#gens, 8))) or "", coque))

	-- 3. rayons
	local dir = P:VectorToWorldSpace(Vector3.new(0, 0, 1))
	local len = 60 - win.Size.Z / 2 - 0.55
	local totA, bloqA, bloqB = 0, 0, 0
	local nomsA, nomsB, fid = {}, {}, {}
	for i = 0, NX - 1 do
		for j = 0, NY - 1 do
			local lx = -37.5 + 75.0 * i / (NX - 1)
			local y = 2.0 + (33.8 - 2.0) * j / (NY - 1)
			local origin = (P * CFrame.new(lx, y - PIVOT_Y, PIVOT_D - 60)).Position
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ignore = {}
			params.FilterDescendantsInstances = ignore
			local firstHit, firstNonHull
			for _ = 1, 12 do
				local r = workspace:Raycast(origin, dir * len, params)
				if not r then break end
				local inst = r.Instance
				if inst.Transparency >= 0.95 or inst == win then
					ignore[#ignore + 1] = inst
					params.FilterDescendantsInstances = ignore
				else
					if not firstHit then firstHit = inst end
					if isHull(inst) then
						ignore[#ignore + 1] = inst
						params.FilterDescendantsInstances = ignore
						if inst:IsA("MeshPart") then fid[inst.Name] = inst.CollisionFidelity.Name end
					else
						firstNonHull = inst
						break
					end
				end
			end
			totA += 1
			if firstHit then
				bloqA += 1
				nomsA[firstHit.Name] = (nomsA[firstHit.Name] or 0) + 1
			end
			if firstNonHull then
				bloqB += 1
				nomsB[firstNonHull:GetFullName()] = (nomsB[firstNonHull:GetFullName()] or 0) + 1
			end
		end
	end
	local function top(t)
		local l = {}
		for k, v in t do l[#l + 1] = ("%s x%d"):format(k, v) end
		table.sort(l)
		return table.concat(l, ", ", 1, math.min(#l, 8))
	end
	note(("  (A) rayons arretes par TOUT (methode MAP-014) : %d sur %d (information) %s"):format(bloqA, totA, bloqA > 0 and ("[" .. top(nomsA) .. "]") or ""))
	local fl = {}
	for k, v in fid do fl[#fl + 1] = k .. "=" .. v end
	table.sort(fl)
	if #fl > 0 then note("  CollisionFidelity des pieces de coque touchees : " .. table.concat(fl, ", ")) end
	check(bloqB == 0, ("%s : (B) rayons arretes hors maillages de coque : %d sur %d%s"):format(n, bloqB, totA, bloqB > 0 and (" [" .. top(nomsB) .. "]") or ""))

	-- 4. comptes
	local parts, meshes, neuves, scripts, lights = 0, 0, 0, 0, 0
	for _, d in ship:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
			if d:IsA("MeshPart") then meshes += 1 end
			if d:GetAttribute("MAP013C") ~= nil then neuves += 1 end
		end
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then scripts += 1 end
		if d:IsA("Light") and d.Enabled then lights += 1 end
	end
	note(("  pieces : %d (dont %d maillages) ; pieces neuves de MAP-013c (porte, enseigne) : %d ; lumieres allumees : %d"):format(parts, meshes, neuves, lights))
	check(scripts == 0, n .. " : aucun script ni Highlight")
	local door, sign = ship:FindFirstChild("Door", true), ship:FindFirstChild("SignPart", true)
	if door and sign and door:IsA("BasePart") and sign:IsA("BasePart") then
		local dl, sl = P:PointToObjectSpace(door.Position), P:PointToObjectSpace(sign.Position)
		check(math.abs(dl.X) > win.Size.X / 2 + 4.5 and door.Transparency < 0.5,
			("%s : porte visible, a x local %.1f (vitre +-%.1f) : a cote, pas devant"):format(n, dl.X, win.Size.X / 2))
		check(sl.Y + PIVOT_Y - sign.Size.Y / 2 >= hi and sign.Transparency < 0.5,
			("%s : enseigne visible, de y %.1f a %.1f, au-dessus de la vitre (haut %.1f)"):format(n, sl.Y + PIVOT_Y - sign.Size.Y / 2, sl.Y + PIVOT_Y + sign.Size.Y / 2, hi))
	end
end

-- 5. ContractChecker
note("--- ContractChecker")
local lines = {}
local conn = LogService.MessageOut:Connect(function(msg, kind)
	if string.find(msg, "[Contrat]", 1, true) then lines[#lines + 1] = { msg = msg, kind = kind } end
end)
local mod = ServerScriptService:FindFirstChild("ContractChecker", true)
if not mod then
	conn:Disconnect()
	check(false, "ContractChecker introuvable dans ServerScriptService")
else
	local ok, err = pcall(function() require(mod).Start() end)
	task.wait(0.5)
	conn:Disconnect()
	if not ok then check(false, "ContractChecker : erreur d'execution : " .. tostring(err)) end
	local red, last = 0, nil
	for _, l in lines do
		local isWarn = l.kind == Enum.MessageType.MessageWarning or l.kind == Enum.MessageType.MessageError
		if l.kind == Enum.MessageType.MessageError then red += 1 end
		if string.find(l.msg, "Contrat :", 1, true) then last = l.msg end
		if isWarn and (string.find(l.msg, "STORE_Z2", 1, true) or string.find(l.msg, "Zone_2", 1, true) or string.find(l.msg, "Navire", 1, true)) then
			note("  ROUGE/ORANGE " .. l.msg)
		end
	end
	note(("lignes [Contrat] lues : %d ; en rouge : %d ; derniere ligne : %s"):format(#lines, red, last or "(aucune)"))
end
note(("[MAP013C %s] termine : %d [OK], %d [ECHEC]. Lecture seule : rien n'a ete ecrit."):format(ETAPE, nOk, nEchec))
return fin()

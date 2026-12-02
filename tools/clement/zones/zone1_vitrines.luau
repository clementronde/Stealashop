--!nocheck
-- zone1_vitrines.luau — grandes vitrines et grande enseigne des deux magasins de la zone 1 (décision de Clément du
-- 01/12 : « On agrandit énormément les vitres des magasins et on met l'enseigne »), sur _PROTO_ZONE1_LONG du DEV.
-- La rue garde 240 studs, les magasins restent à leur place, les noms du contrat ne changent pas.
--
-- Hauteur de vitre, par le calcul (caméra du jeu : FOV vertical 70°, écran 16:9, donc FOV horizontal 102,4° ;
-- joueur au milieu de la chaussée, vitre à 120 studs de côté) : un point de la vitre sort de l'écran quand il est à
-- 120 / tan(51,2°) = 96,4 studs devant la caméra. À cette profondeur, la hauteur de l'écran couvre
-- 2 × 96,4 × tan(35°) = 135 studs ; 25 % = 33,8 studs : vitre de 34 de haut (H), bas de la vitre inchangé.
-- Largeur : tout le devant du magasin (Bounds), sauf la porte et 2 studs de marge.
--
-- Le magasin est le rez-de-chaussée d'une rangée de maisons (CoqueNord / CoqueSud, posées à 34,3). Ce script :
--   1. étire Window, WindowFractured et ses Shard_NN dans le repère de la vitre ;
--   2. donne au rideau Shutter la largeur et la hauteur de la vitre. Le code le fait tomber de sa propre hauteur
--      (StoreHeistService.findShutter) : ouvert, il est donc juste au-dessus de la vitre, caché dans le bandeau de
--      l'enseigne puis derrière la façade des maisons, avec un panneau sombre devant lui ;
--   3. coupe les murs de façade autour de l'ouverture ; range l'ancien cadre, le linteau, l'auvent, l'ancien bandeau
--      d'enseigne et le premier étage qui traversaient la vitre (ServerStorage/MapBackups) ;
--   4. monte les maisons au-dessus du magasin de la hauteur gagnée, et bâtit le bandeau de l'enseigne entre la vitre
--      et les maisons ; SignPart y devient une grande enseigne (largeur de la vitre + 6, SIGN_H de haut) ;
--   5. pose derrière le haut du verre, au-dessus du plafond, un bandeau d'affiches (comme une vraie vitrine).
-- Sans script, tag ni Highlight. Refuse de s'appliquer deux fois.
local P = _G.Z1V or {}
local L = workspace[P.NAME or "_PROTO_ZONE1_LONG"]
local OX = L:GetAttribute("OX") or 2400
local H = P.H or 34
local MARGIN = 2
local SIGN_H = P.SIGN_H or 12
if L:GetAttribute("VITRINES") == H then return L.Name .. " : vitrines déjà agrandies" end
local function hex(h) return Color3.fromHex(h) end
local MB = game.ServerStorage.MapBackups
local BK = MB:FindFirstChild("2026-12-01_zone1_vitrines") or Instance.new("Folder")
BK.Name = "2026-12-01_zone1_vitrines" BK.Parent = MB
local function stash(inst)
	inst:SetAttribute("_Parent", inst.Parent:GetFullName())
	inst.Parent = BK
end
local right = Vector3.new(1, 0, 0)
local function ext(cf, sz, axis) return math.abs(cf.RightVector:Dot(axis)) * sz.X + math.abs(cf.UpVector:Dot(axis)) * sz.Y + math.abs(cf.LookVector:Dot(axis)) * sz.Z end
local function box(inst) if inst:IsA("BasePart") then return inst.CFrame, inst.Size end return inst:GetBoundingBox() end
local report = {}

for _, spec in { { "PROTO_Z1_Superette", "CoqueNord", "Superette" }, { "PROTO_Z1_Kiosque", "CoqueSud", "Kiosque" } } do
	local S = L:FindFirstChild(spec[1])
	local C = L:FindFirstChild(spec[2])
	local win, frac, shutter, door, bounds, sign = S.Window, S.WindowFractured, S.Shutter, S.Door, S.Bounds, S.SignPart
	local wcf, wsz = box(win)
	local toStreet = Vector3.new(0, 0, (wcf.Position - bounds.Position).Z > 0 and 1 or -1)
	local zs = toStreet.Z
	local w0, h0 = ext(wcf, wsz, right), ext(wcf, wsz, Vector3.yAxis)
	local bottom = wcf.Position.Y - h0 / 2
	local plane = wcf.Position.Z
	local function nOf(z) return (z - plane) * zs end -- distance vers la rue depuis le plan du verre
	local fx0 = bounds.Position.X - ext(bounds.CFrame, bounds.Size, right) / 2
	local fx1 = bounds.Position.X + ext(bounds.CFrame, bounds.Size, right) / 2
	local x0, x1 = fx0 + MARGIN, fx1 - MARGIN
	do
		local dcf, dsz = box(door)
		local d0, d1 = dcf.Position.X - ext(dcf, dsz, right) / 2, dcf.Position.X + ext(dcf, dsz, right) / 2
		if (d0 + d1) / 2 > wcf.Position.X then x1 = math.min(x1, d0 - MARGIN) else x0 = math.max(x0, d1 + MARGIN) end
	end
	local W1 = x1 - x0
	local su, sv = W1 / w0, H / h0
	local TOP = bottom + H + 2 + SIGN_H + 1.3 -- dessous des maisons
	local oldF = CFrame.fromMatrix(Vector3.new(wcf.Position.X, bottom + h0 / 2, plane), right, Vector3.yAxis, toStreet)
	local newF = CFrame.fromMatrix(Vector3.new((x0 + x1) / 2, bottom + H / 2, plane), right, Vector3.yAxis, toStreet)
	local function stretch(p, F0, F1, a, b, oy, ny)
		local l = F0:ToObjectSpace(p.CFrame)
		local rot = l - l.Position
		local s = p.Size
		local function sc(axis)
			if math.abs(axis.X) > 0.98 then return a elseif math.abs(axis.Y) > 0.98 then return b elseif math.abs(axis.Z) > 0.98 then return 1 end
			return math.sqrt(a * b)
		end
		p.Size = Vector3.new(s.X * sc(rot.RightVector), s.Y * sc(rot.UpVector), s.Z * sc(rot.LookVector))
		p.CFrame = F1 * CFrame.new(l.Position.X * a, (l.Position.Y - oy) * b + ny, l.Position.Z) * rot
	end
	-- 1. vitre et éclats (bas fixe)
	local moved = 0
	for _, root in { win, frac } do
		if root:IsA("BasePart") then stretch(root, oldF, newF, su, sv, -h0 / 2, -H / 2) moved += 1 end
		for _, d in root:GetDescendants() do if d:IsA("BasePart") then stretch(d, oldF, newF, su, sv, -h0 / 2, -H / 2) moved += 1 end end
	end
	if frac:IsA("Model") then frac.WorldPivot = newF * CFrame.new(0, -H / 2, 0) end
	-- 2. rideau : largeur et hauteur de la vitre, ouvert juste au-dessus d'elle, même retrait vers la rue qu'avant
	local shN
	do
		local scf, ssz = box(shutter)
		local sw, sh = ext(scf, ssz, right), ext(scf, ssz, Vector3.yAxis)
		shN = nOf(scf.Position.Z)
		local F0 = CFrame.fromMatrix(scf.Position, right, Vector3.yAxis, toStreet)
		local F1 = CFrame.fromMatrix(Vector3.new((x0 + x1) / 2, bottom + H + H / 2, plane + zs * shN), right, Vector3.yAxis, toStreet)
		local a, b = W1 / sw, H / sh
		local pivotL = F0:ToObjectSpace(shutter:GetPivot())
		if shutter:IsA("BasePart") then stretch(shutter, F0, F1, a, b, 0, 0) end
		for _, d in shutter:GetDescendants() do if d:IsA("BasePart") then stretch(d, F0, F1, a, b, 0, 0) end end
		if shutter:IsA("Model") then shutter.WorldPivot = F1 * CFrame.new(pivotL.Position.X * a, pivotL.Position.Y * b, pivotL.Position.Z) * (pivotL - pivotL.Position) end
	end
	-- 3. façade : murs coupés, décor qui traverse l'ouverture rangé
	local cut, stashed = 0, 0
	local wallCol, wallMat, wallVar = hex("f2d9a6"), Enum.Material.Plastic, ""
	local wallN0, wallN1 = -1.1, 2.5
	local lift = TOP - 34.3
	local cor = S.Facade:FindFirstChild("Cornice")
	if cor then cor.CFrame = cor.CFrame + Vector3.new(0, lift, 0) end
	local parts = {}
	for _, d in S.Facade:GetDescendants() do if d:IsA("BasePart") and d.Name ~= "Cornice" then table.insert(parts, d) end end
	for _, p in parts do
		local px0, px1 = p.Position.X - ext(p.CFrame, p.Size, right) / 2, p.Position.X + ext(p.CFrame, p.Size, right) / 2
		local py0, py1 = p.Position.Y - ext(p.CFrame, p.Size, Vector3.yAxis) / 2, p.Position.Y + ext(p.CFrame, p.Size, Vector3.yAxis) / 2
		local dz = ext(p.CFrame, p.Size, Vector3.zAxis)
		local n0, n1 = nOf(p.Position.Z - dz / 2), nOf(p.Position.Z + dz / 2)
		if n0 > n1 then n0, n1 = n1, n0 end
		if px1 > x0 + 0.05 and px0 < x1 - 0.05 and n1 > -2.5 and n0 < 4 and py1 > bottom - 1 and py0 < bottom + H + 1 then
			local isWall = math.abs(p.CFrame.UpVector.Y) > 0.999 and not p.Name:match("^SignBorder") and not p.Name:match("^Frame_")
			if isWall then
				if p.Name == "UpperFacade" then wallCol, wallMat, wallVar, wallN0, wallN1 = p.Color, p.Material, p.MaterialVariant, n0, n1 end
				local pieces = {}
				if px0 < x0 then table.insert(pieces, { px0, x0, py0, py1 }) end
				if px1 > x1 then table.insert(pieces, { x1, px1, py0, py1 }) end
				local mx0, mx1 = math.max(px0, x0), math.min(px1, x1)
				if py0 < bottom - 0.8 then table.insert(pieces, { mx0, mx1, py0, bottom - 0.8 }) end
				if py1 > bottom + H + 0.8 then table.insert(pieces, { mx0, mx1, bottom + H + 0.8, py1 }) end
				for _, q in pieces do
					if q[2] - q[1] > 0.05 and q[4] - q[3] > 0.05 then
						local c = p:Clone()
						for _, ch in c:GetChildren() do if ch:IsA("SurfaceGui") or ch:IsA("Decal") or ch:IsA("Texture") then ch:Destroy() end end
						c.Size = Vector3.new(q[2] - q[1], q[4] - q[3], dz)
						c.CFrame = CFrame.new((q[1] + q[2]) / 2, (q[3] + q[4]) / 2, p.Position.Z)
						c.Parent = p.Parent
					end
				end
				stash(p) cut += 1
			else
				stash(p) stashed += 1
			end
		end
	end
	-- les murs de façade montent jusqu'aux maisons (bandeau de l'enseigne), pilastres et corniche aussi
	for _, p in S.Facade:GetDescendants() do
		if p:IsA("BasePart") then
			local py1 = p.Position.Y + p.Size.Y / 2
			if math.abs(py1 - 33.6) < 0.3 and (p.Name:match("^UpperFacade") or p.Name:match("^Pilaster")) then
				local py0 = p.Position.Y - p.Size.Y / 2
				p.Size = Vector3.new(p.Size.X, TOP - py0, p.Size.Z)
				p.CFrame = CFrame.new(p.Position.X, (py0 + TOP) / 2, p.Position.Z)
			end
		end
	end
	if S:FindFirstChild("Awning") then stash(S.Awning) stashed += 1 end
	local band = L.BandesEnseignes:FindFirstChild(spec[3])
	if band then stash(band) stashed += 1 end
	-- 4. maisons au-dessus du magasin : montées de la hauteur gagnée ; le premier étage qui traverse la vitre est rangé
	local lifted = 0
	for _, m in C:GetChildren() do
		local cf, sz = box(m)
		local mx0, mx1, my0 = cf.Position.X - sz.X / 2, cf.Position.X + sz.X / 2, cf.Position.Y - sz.Y / 2
		if mx0 > fx0 - 6 and mx1 < fx1 + 6 then
			if my0 > 30 then
				if m:IsA("Model") then m:PivotTo(m:GetPivot() + Vector3.new(0, lift, 0)) else m.CFrame = m.CFrame + Vector3.new(0, lift, 0) end
				lifted += 1
			elseif my0 < bottom + H then stash(m) stashed += 1 end
		end
	end
	local Fac = Instance.new("Model") Fac.Name = "Vitrine_Agrandie" Fac.Parent = S
	local function slab(name, ax0, ax1, ay0, ay1, an0, an1, col, mat)
		local p = Instance.new("Part") p.Name = name p.Anchored = true
		p.Size = Vector3.new(ax1 - ax0, ay1 - ay0, an1 - an0)
		p.CFrame = CFrame.new((ax0 + ax1) / 2, (ay0 + ay1) / 2, plane + zs * (an0 + an1) / 2)
		p.Color = col or wallCol p.Material = mat or wallMat p.MaterialVariant = mat and "" or wallVar
		p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = Fac
		return p
	end
	-- bandeau plein au-dessus de la vitre (cache le rideau ouvert), panneau sombre derrière les maisons
	slab("Bandeau_Enseigne", x0, x1, bottom + H + 0.8, TOP, wallN0, wallN1)
	slab("Rideau_Cache", x0 - 0.5, x1 + 0.5, TOP, bottom + 2 * H + 2, shN + 0.45, shN + 0.85, hex("1e2230"), Enum.Material.SmoothPlastic).CastShadow = false
	local DARK = hex("1d2440")
	slab("Vitrine_Linteau", x0 - 0.6, x1 + 0.6, bottom + H, bottom + H + 0.8, -0.6, 0.9, DARK, Enum.Material.SmoothPlastic)
	slab("Vitrine_Appui", x0 - 0.6, x1 + 0.6, bottom - 0.8, bottom, -0.6, 0.9, DARK, Enum.Material.SmoothPlastic)
	for _, x in { x0, x1 } do slab("Vitrine_Montant", x - 0.6, x + 0.6, bottom - 0.8, bottom + H + 0.8, -0.6, 0.9, DARK, Enum.Material.SmoothPlastic) end
	local nM = math.max(1, math.floor(W1 / 26))
	-- grande enseigne
	do
		local sw = W1 + 6
		local cx, cy = (x0 + x1) / 2, bottom + H + 2 + SIGN_H / 2
		slab("Enseigne_Cadre", cx - sw / 2 - 0.6, cx + sw / 2 + 0.6, cy - SIGN_H / 2 - 0.6, cy + SIGN_H / 2 + 0.6, wallN1, wallN1 + 0.4, hex("ffffff"), Enum.Material.SmoothPlastic)
		sign.Size = Vector3.new(sw, SIGN_H, 0.9)
		local at = Vector3.new(cx, cy, plane + zs * (wallN1 + 0.85))
		sign.CFrame = CFrame.lookAt(at, at + toStreet)
		for _, g in sign:GetDescendants() do
			if g:IsA("SurfaceGui") then g.Face = Enum.NormalId.Front g.MaxDistance = 500
			elseif g:IsA("TextLabel") then g.TextScaled = true g.TextWrapped = true end
		end
	end
	-- 5. bandeau d'affiches derrière le haut du verre (au-dessus du plafond intérieur)
	local ceilY = bounds.Position.Y + ext(bounds.CFrame, bounds.Size, Vector3.yAxis) / 2
	if ceilY < bottom + H - 1 then
		local B = slab("Vitrine_Fond_Haut", x0, x1, ceilY, bottom + H, -1.05, -0.65, hex("1b1e3a"), Enum.Material.SmoothPlastic)
		B.CastShadow = false
		local n = math.max(2, nM)
		local texts = { "BIG SALE", "-50%", "NEW!", "OPEN 24/7", "BEST PRICES" }
		local cols = { hex("ffd23f"), hex("ff4f6d"), hex("4fd1ff"), hex("7dff8a"), hex("ffffff") }
		for i = 1, n do
			local aw = W1 / n
			local ax = x0 + (i - 0.5) * aw
			local a = slab("Vitrine_Affiche", ax - aw * 0.42, ax + aw * 0.42, ceilY + 1.2, bottom + H - 1.2, -0.65, -0.55, cols[(i + (zs > 0 and 2 or 0) - 1) % #cols + 1], Enum.Material.SmoothPlastic)
			a.CastShadow = false a.CanCollide = false
			local g = Instance.new("SurfaceGui") g.Face = zs > 0 and Enum.NormalId.Back or Enum.NormalId.Front
			g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 12 g.MaxDistance = 300 g.LightInfluence = 0 g.Parent = a
			local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(1, 1) t.BackgroundTransparency = 1 t.Text = texts[(i + (zs > 0 and 2 or 0) - 1) % #texts + 1]
			t.TextScaled = true t.TextWrapped = true t.Font = Enum.Font.GothamBlack t.TextColor3 = hex("1b1e3a") t.Parent = g
		end
	end
	for _, d in Fac:GetDescendants() do if d:IsA("BasePart") and d.Size.Magnitude < 4 then d.CastShadow = false end end
	table.insert(report, string.format("%s : vitre %.1f × %.1f → %.1f × %d (x %.1f..%.1f, bas %.1f) ; %d pièces de vitre et d'éclats ; rideau %.1f × %d ; enseigne %.0f × %d ; %d murs coupés, %d décors rangés ; %d maisons montées de %.1f ; plafond %.1f",
		spec[1], w0, h0, W1, H, x0 - OX, x1 - OX, bottom, moved, W1, H, W1 + 6, SIGN_H, cut, stashed, lifted, lift, ceilY))
end
L:SetAttribute("VITRINES", H)
return table.concat(report, "\n")

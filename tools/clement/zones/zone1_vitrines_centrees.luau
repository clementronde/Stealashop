--!nocheck
-- zone1_vitrines_centrees.luau — demande de Clément (01/12, relayée par le Chef) : « La vitre de la boutique doit être au
-- centre de la boutique. » Sur _PROTO_ZONE1_LONG, après zone1_vitrines.luau, zone1_toits.luau et zone1_finitions.luau.
-- Les magasins restent à leur place et les noms du contrat ne changent pas.
--   1. Vitre (Window, WindowFractured et ses éclats, Shutter), cadre, fond haut et affiches, cache du rideau, cadre
--      d'enseigne et SignPart glissés pour que la vitre soit au centre de Bounds (x 130).
--   2. Porte (Door) déplacée dans la bande de façade libre d'un côté de la vitre (côté de l'ancienne porte) ; tapis
--      d'entrée (EntranceMat) derrière elle.
--   3. Murs de façade refaits autour des nouvelles ouvertures : mur bas (0,5..15,5, comme FrontWall), mur haut
--      (15,5..dessous des maisons, comme UpperFacade, cache aussi le rideau ouvert), linteau et socle ; les anciens
--      morceaux et l'ancien bandeau d'enseigne sont rangés.
--   4. Panneau (SNACKS & DRINKS / NEWS & CANDY) sur l'autre bande ; néon OPEN 24/7 au-dessus de la porte.
--   5. InfoPoint (BB_StoreInfo) au-dessus de l'enseigne, au centre ; ReqSignPoint devant le panneau, hors de la vitre.
--   6. Rien devant la vitre : le couloir devant la nouvelle vitre est dégagé ; ce qui avait été rangé devant l'ancienne
--      vitre et qui n'est plus devant (ni devant la porte) revient ; témoins sur la bande du panneau.
-- Sauvegardes : ServerStorage/MapBackups/2026-12-01_zone1_vitrines_centrees. Sans script, tag ni Highlight.
local L = workspace._PROTO_ZONE1_LONG
if L:GetAttribute("VITRINES_CENTREES") then return "déjà fait" end
local OX = L:GetAttribute("OX") or 2400
local function hex(h) return Color3.fromHex(h) end
local MB = game.ServerStorage.MapBackups
local BK = MB:FindFirstChild("2026-12-01_zone1_vitrines_centrees") or Instance.new("Folder")
BK.Name = "2026-12-01_zone1_vitrines_centrees" BK.Parent = MB
local function stash(i) i:SetAttribute("_Parent", i.Parent:GetFullName()) i.Parent = BK end
local function bx(i)
	if i:IsA("BasePart") then return i.Position - i.Size / 2, i.Position + i.Size / 2 end
	if i:IsA("Model") then local cf, s = i:GetBoundingBox() return cf.Position - s / 2, cf.Position + s / 2 end
	local lo, hi
	for _, d in i:GetDescendants() do if d:IsA("BasePart") then local a, b = d.Position - d.Size / 2, d.Position + d.Size / 2 lo = lo and lo:Min(a) or a hi = hi and hi:Max(b) or b end end
	return lo, hi
end
local function shift(i, dx)
	local v = Vector3.new(dx, 0, 0)
	if i:IsA("Model") then i:PivotTo(i:GetPivot() + v) elseif i:IsA("BasePart") then i.CFrame = i.CFrame + v
	elseif i:IsA("Attachment") then i.WorldPosition = i.WorldPosition + v end
end
local report = {}
local SPECS = {
	{ store = "PROTO_Z1_Superette", text = "SNACKS & DRINKS", panel = hex("ffd23f"), ink = hex("e8413c") },
	{ store = "PROTO_Z1_Kiosque", text = "NEWS & CANDY", panel = hex("ff4f8b"), ink = hex("1f6fd6") },
}
local corridors = {}
for _, sp in SPECS do
	local S = L[sp.store]
	local b, win = S.Bounds, S.Window
	local zs = (win.Position - b.Position).Z > 0 and 1 or -1
	local plane = win.Position.Z
	local function Z(n) return plane + zs * n end
	local W1, H = win.Size.X, win.Size.Y
	local bottom = win.Position.Y - H / 2
	local fx0, fx1 = 74.0 + OX, 186.0 + OX -- entre les pilastres
	local cx = b.Position.X
	local dx = cx - win.Position.X
	local x0, x1 = cx - W1 / 2, cx + W1 / 2
	local F = S.Vitrine_Agrandie
	local TOP = F.Bandeau_Enseigne.Position.Y + F.Bandeau_Enseigne.Size.Y / 2
	-- 1. vitre et tout ce qui la suit
	for _, i in { win, S.WindowFractured, S.Shutter, S.SignPart } do shift(i, dx) end
	if S.WindowFractured:IsA("Model") then S.WindowFractured.WorldPivot = S.WindowFractured.WorldPivot + Vector3.new(dx, 0, 0) end
	for _, c in F:GetChildren() do
		if c.Name == "Bandeau_Enseigne" or c.Name == "Mur_Porte" then stash(c) else shift(c, dx) end
	end
	-- 2. porte : du côté de l'ancienne porte, au milieu de la bande libre
	local dlo, dhi = bx(S.Door)
	local dw = dhi.X - dlo.X
	local doorRight = (dlo.X + dhi.X) / 2 > cx
	local bandA0, bandA1 = doorRight and x1 + 1.2 or fx0, doorRight and fx1 or x0 - 1.2 -- bande de la porte
	local bandB0, bandB1 = doorRight and fx0 or x1 + 1.2, doorRight and x0 - 1.2 or fx1 -- bande du panneau
	local dcx = (bandA0 + bandA1) / 2
	shift(S.Door, dcx - (dlo.X + dhi.X) / 2)
	local dx0, dx1 = dcx - dw / 2, dcx + dw / 2
	local mat = S.Interior:FindFirstChild("EntranceMat")
	if mat then mat.CFrame = CFrame.new(dcx, mat.Position.Y, mat.Position.Z) * (mat.CFrame - mat.CFrame.Position) mat.Size = Vector3.new(math.min(mat.Size.X, dw + 2), mat.Size.Y, mat.Size.Z) end
	-- 3. murs de façade
	local wallCol, wallMat, wallVar, lintCol, plinCol = hex("f2d9a6"), Enum.Material.Plastic, "", hex("e8413c"), hex("59616d")
	for _, p in S.Facade:GetChildren() do
		if p:IsA("BasePart") then
			local lo, hi = bx(p)
			local front = math.max(math.abs(lo.Z), math.abs(hi.Z)) < 122.6 and math.min(math.abs(lo.Z), math.abs(hi.Z)) > 116
			if front and (p.Name:match("^UpperFacade") or p.Name:match("^FrontWall") or p.Name:match("^Lintel") or p.Name:match("^Plinth") or p.Name:match("^SignBorder")) then
				if p.Name:match("^UpperFacade") then wallCol, wallMat, wallVar = p.Color, p.Material, p.MaterialVariant end
				if p.Name:match("^Lintel") then lintCol = p.Color end
				if p.Name:match("^Plinth") then plinCol = p.Color end
				stash(p)
			end
		end
	end
	local Mw = Instance.new("Model") Mw.Name = "Facade_Centree" Mw.Parent = S.Facade
	local function slab(name, ax0, ax1, ay0, ay1, an0, an1, col, m, v)
		if ax1 - ax0 < 0.05 or ay1 - ay0 < 0.05 then return end
		local p = Instance.new("Part") p.Name = name p.Anchored = true
		p.Size = Vector3.new(ax1 - ax0, ay1 - ay0, an1 - an0)
		p.CFrame = CFrame.new((ax0 + ax1) / 2, (ay0 + ay1) / 2, Z((an0 + an1) / 2))
		p.Color = col p.Material = m or wallMat p.MaterialVariant = v or wallVar
		p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = Mw
		return p
	end
	-- découpe d'une couche [y0,y1] en rectangles hors des ouvertures
	local function layer(name, y0, y1, n0, n1, holes, col, m, v)
		local xs = { fx0, fx1 }
		for _, h in holes do table.insert(xs, math.clamp(h[1], fx0, fx1)) table.insert(xs, math.clamp(h[2], fx0, fx1)) end
		table.sort(xs)
		for i = 1, #xs - 1 do
			local a, c = xs[i], xs[i + 1]
			if c - a > 0.05 then
				local mid = (a + c) / 2
				local cuts = {}
				for _, h in holes do if mid > h[1] and mid < h[2] then table.insert(cuts, { math.max(h[3], y0), math.min(h[4], y1) }) end end
				table.sort(cuts, function(p, q) return p[1] < q[1] end)
				local y = y0
				for _, cut in cuts do if cut[2] > cut[1] then slab(name, a, c, y, cut[1], n0, n1, col, m, v) y = math.max(y, cut[2]) end end
				slab(name, a, c, y, y1, n0, n1, col, m, v)
			end
		end
	end
	local winHole = { x0 - 0.6, x1 + 0.6, bottom - 0.8, bottom + H + 0.8 }
	local doorHole = { dx0 - 0.5, dx1 + 0.5, 0.3, 15.0 }
	layer("FrontWall", 0.5, 15.5, -1.1, 1.2, { winHole, doorHole }, wallCol)
	layer("UpperFacade", 15.5, TOP, -1.1, 2.5, { winHole }, wallCol)
	layer("Lintel", 15.3, 16.5, 2.5, 2.9, { winHole }, lintCol, Enum.Material.Plastic, "")
	layer("Plinth", 0.3, 2.0, 1.2, 1.7, { winHole, doorHole }, plinCol, Enum.Material.Plastic, "")
	-- 4. panneau et néon
	local P = Instance.new("Model") P.Name = "Mur_Porte" P.Parent = F
	local function pp(name, w, h, x, y, n0, n1, col, m)
		local q = Instance.new("Part") q.Name = name q.Anchored = true q.CastShadow = false
		q.Size = Vector3.new(w, h, n1 - n0)
		q.CFrame = CFrame.lookAt(Vector3.new(x, y, Z((n0 + n1) / 2)), Vector3.new(x, y, Z(50)))
		q.Color = col q.Material = m or Enum.Material.SmoothPlastic q.Parent = P
		return q
	end
	local pcx = (bandB0 + bandB1) / 2
	local pw = math.min(24, bandB1 - bandB0 - 3)
	pp("Pub_Cadre", pw + 1.2, 19.2, pcx, 26, 2.5, 3.2, hex("1d2440"))
	local pub = pp("Pub_Panneau", pw, 18, pcx, 26, 3.2, 3.4, sp.panel)
	local g = Instance.new("SurfaceGui") g.Face = Enum.NormalId.Front g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 10 g.MaxDistance = 400 g.LightInfluence = 0.2 g.Parent = pub
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(0.86, 0.8) t.Position = UDim2.fromScale(0.07, 0.1) t.BackgroundTransparency = 1
	t.Text = sp.text t.TextScaled = true t.TextWrapped = true t.Font = Enum.Font.FredokaOne t.TextColor3 = sp.ink t.Parent = g
	local st = Instance.new("UIStroke") st.Color = hex("ffffff") st.Thickness = 4 st.Parent = t
	local o = pp("Open_Neon", 10, 3.6, dcx, 19.5, 2.9, 3.2, hex("ff3b5c"), Enum.Material.Neon)
	local g2 = Instance.new("SurfaceGui") g2.Face = Enum.NormalId.Front g2.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g2.PixelsPerStud = 10 g2.MaxDistance = 400 g2.LightInfluence = 0 g2.Parent = o
	local t2 = t:Clone() t2.Text = "OPEN 24/7" t2.TextColor3 = hex("ffffff") t2.Font = Enum.Font.GothamBlack t2.Parent = g2 t2.UIStroke.Color = hex("8a0f25")
	pp("Open_Cadre", 10.8, 4.4, dcx, 19.5, 2.5, 2.9, hex("1d2440"))
	-- 5. points d'accroche
	local info = b:FindFirstChild("InfoPoint")
	if info then info.WorldPosition = Vector3.new(cx, TOP + 4, info.WorldPosition.Z) end
	local req = b:FindFirstChild("ReqSignPoint")
	if req then req.WorldPosition = Vector3.new(pcx, req.WorldPosition.Y, req.WorldPosition.Z) end
	table.insert(corridors, { x0 = x0 - 1, x1 = x1 + 1, z0 = math.min(zs * 64.4, plane), z1 = math.max(zs * 64.4, plane), d0 = dx0 - 2, d1 = dx1 + 2, pcx = pcx, S = S })
	table.insert(report, string.format("%s : vitre x %.1f..%.1f (glissée de %.1f), porte x %.1f..%.1f, panneau à x %.1f, InfoPoint y %.1f", sp.store, x0 - OX, x1 - OX, dx, dx0 - OX, dx1 - OX, pcx - OX, TOP + 4))
end
-- 6. devant les vitres
local function inC(lo, hi, withDoor)
	if not lo then return nil end
	for _, c in corridors do
		if hi.Z > c.z0 and lo.Z < c.z1 then
			if hi.X > c.x0 and lo.X < c.x1 then return c end
			if withDoor and hi.X > c.d0 and lo.X < c.d1 then return c end
		end
	end
end
local out, back = 0, 0
local function scan(folder)
	for _, it in folder:GetChildren() do
		if it:IsA("Folder") then scan(it) else local lo, hi = bx(it) if inC(lo, hi, false) then stash(it) out += 1 end end
	end
end
local fan = L.Marche:FindFirstChild("Fanions")
if fan then fan.Parent = nil end
scan(L.Marche) scan(L.Decor_Allonge) scan(L.Street_Zone1.Ambience)
if fan then fan.Parent = L.Marche end
for _, d in L:GetDescendants() do if d:IsA("Model") and d.Name:match("^Lamp") then local lo, hi = bx(d) if inC(lo, hi, false) then stash(d) out += 1 end end end
local DV = MB:FindFirstChild("2026-12-01_zone1_devant_vitres")
if DV then
	for _, it in DV:GetChildren() do
		local path = it:GetAttribute("_Parent") or ""
		if path:match("_PROTO_ZONE1_LONG%.Marche") or path:match("_PROTO_ZONE1_LONG%.Decor_Allonge") or path:match("_PROTO_ZONE1_LONG%.Street_Zone1%.Ambience") then
			local lo, hi = bx(it)
			if lo and not inC(lo, hi, true) and not (it.Name:match("^Mat_") or it.Name:match("^Fanion") or it.Name == "Corde") then
				local parent = game
				for seg in string.gmatch(path, "[^%.]+") do if parent then parent = parent:FindFirstChild(seg) end end
				if parent and parent ~= game then it.Parent = parent it:SetAttribute("_Parent", nil) back += 1 end
			end
		end
	end
end
for _, wn in L.Witnesses:GetChildren() do
	local cf = wn:GetBoundingBox()
	local best, bd
	for _, c in corridors do local d = math.abs(cf.Position.Z - c.S.Window.Position.Z) if not bd or d < bd then best, bd = c, d end end
	if best then wn:PivotTo(wn:GetPivot() + Vector3.new(best.pcx - cf.Position.X, 0, 0)) end
end
table.insert(report, string.format("%d objets rangés devant les nouvelles vitres, %d remis (plus devant) ; témoins devant les panneaux", out, back))
L:SetAttribute("VITRINES_CENTREES", true)
return table.concat(report, "\n")

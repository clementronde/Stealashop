--!nocheck
-- zone1_finitions.luau — finitions de la zone 1 du 01/12 au soir, à lancer après zone1_vitrines.luau (et avant ou après
-- zone1_toits.luau), sur _PROTO_ZONE1_LONG. Reprend ce qui a été fait à la main pendant la repasse :
--   1. Enseignes SignPart : PixelsPerStud 10 (TextScaled plafonne à 100 px : à 26,7 px/stud le texte restait minuscule).
--   2. Affiches derrière le haut de la vitre : un SurfaceGui derrière le verre (Glass, transparence 0,55) ne s'affiche
--      pas ; les textes sont remplacés par des bandes opaques (cadre blanc, bande sombre, bande claire).
--   3. Mur plein au-dessus de la porte : panneau « SNACKS & DRINKS » (Mini Mart) ou « NEWS & CANDY » (Kiosque) et
--      néon « OPEN 24/7 ».
--   4. Fin de la chaussée (FondEtRessaut/Sol_Route) : même couleur et même matière que la rue.
--   5. Règle de Clément : « Rien ne doit être devant la vitre ». Tout ce qui est entre la bordure du trottoir (±64,4) et
--      la vitre, sur sa largeur + 1, est rangé (étals, arbres, bancs, poubelles, lampadaires, vitrine extérieure
--      Showcase, jardinières Decor, abeilles d'ambiance) ; les guirlandes qui passent devant une vitre sont retirées ;
--      les témoins vont sur le mur plein, hors de la vitre et de la porte.
-- Pièces retirées : ServerStorage/MapBackups/2026-12-01_zone1_devant_vitres. Sans script, tag ni Highlight.
local L = workspace._PROTO_ZONE1_LONG
local OX = L:GetAttribute("OX") or 2400
local function hex(h) return Color3.fromHex(h) end
local MB = game.ServerStorage.MapBackups
local BK = MB:FindFirstChild("2026-12-01_zone1_devant_vitres") or Instance.new("Folder")
BK.Name = "2026-12-01_zone1_devant_vitres" BK.Parent = MB
local function stash(i) i:SetAttribute("_Parent", i.Parent:GetFullName()) i.Parent = BK end
local report = {}
local STORES = { { "PROTO_Z1_Superette", "SNACKS & DRINKS", hex("ffd23f"), hex("e8413c") }, { "PROTO_Z1_Kiosque", "NEWS & CANDY", hex("ff4f8b"), hex("1f6fd6") } }

-- 1 et 2
for _, spec in STORES do
	local S = L[spec[1]]
	local g = S.SignPart:FindFirstChildWhichIsA("SurfaceGui") if g then g.PixelsPerStud = 10 end
	local F = S.Vitrine_Agrandie
	for _, a in F:GetChildren() do
		if a.Name == "Vitrine_Affiche" and a:FindFirstChildWhichIsA("SurfaceGui") then
			local sg = a:FindFirstChildWhichIsA("SurfaceGui")
			if sg then sg:Destroy() end
			local zs = a.Position.Z > 0 and -1 or 1
			local w, h = a.Size.X, a.Size.Y
			local function bar(name, bw, bh, dy, col)
				local p = Instance.new("Part") p.Name = name p.Anchored = true p.CanCollide = false p.CastShadow = false
				p.Material = Enum.Material.SmoothPlastic p.Color = col p.Size = Vector3.new(bw, bh, 0.04)
				p.CFrame = CFrame.new(a.Position.X, a.Position.Y + dy, a.Position.Z + zs * 0.07) p.Parent = F
			end
			bar("Affiche_Cadre_H", w - 1.2, 0.35, h / 2 - 0.8, hex("ffffff"))
			bar("Affiche_Cadre_B", w - 1.2, 0.35, -h / 2 + 0.8, hex("ffffff"))
			bar("Affiche_Bande", w * 0.7, h * 0.28, 0.9, hex("1b1e3a"))
			bar("Affiche_Bande", w * 0.45, h * 0.14, -1.6, hex("ffffff"))
		end
	end
end
-- 3
for _, spec in STORES do
	local S = L[spec[1]]
	local F = S.Vitrine_Agrandie
	local old = F:FindFirstChild("Mur_Porte") if old then old:Destroy() end
	local M = Instance.new("Model") M.Name = "Mur_Porte" M.Parent = F
	local win, b = S.Window, S.Bounds
	local zs = (win.Position - b.Position).Z > 0 and 1 or -1
	local fx0, fx1 = b.Position.X - b.Size.X / 2, b.Position.X + b.Size.X / 2
	local w0, w1 = win.Position.X - win.Size.X / 2, win.Position.X + win.Size.X / 2
	local a0, a1
	if S.Door:GetPivot().Position.X > win.Position.X then a0, a1 = w1 + 1.2, fx1 - 0.8 else a0, a1 = fx0 + 0.8, w0 - 1.2 end
	local cx, plane, front = (a0 + a1) / 2, win.Position.Z, 2.5
	local function p(name, w, h, y, n0, n1, col, mat)
		local q = Instance.new("Part") q.Name = name q.Anchored = true q.CastShadow = false
		q.Size = Vector3.new(w, h, n1 - n0)
		q.CFrame = CFrame.lookAt(Vector3.new(cx, y, plane + zs * (n0 + n1) / 2), Vector3.new(cx, y, plane + zs * 50))
		q.Color = col q.Material = mat or Enum.Material.SmoothPlastic q.Parent = M
		return q
	end
	local pw = math.min(24, a1 - a0 - 4)
	p("Pub_Cadre", pw + 1.2, 13.2, 26, front, front + 0.3, hex("1d2440"))
	local pub = p("Pub_Panneau", pw, 12, 26, front + 0.3, front + 0.5, spec[3])
	local g = Instance.new("SurfaceGui") g.Face = Enum.NormalId.Front g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 10 g.MaxDistance = 400 g.LightInfluence = 0.2 g.Parent = pub
	local t = Instance.new("TextLabel") t.Size = UDim2.fromScale(0.9, 0.8) t.Position = UDim2.fromScale(0.05, 0.1) t.BackgroundTransparency = 1
	t.Text = spec[2] t.TextScaled = true t.TextWrapped = true t.Font = Enum.Font.FredokaOne t.TextColor3 = spec[4] t.Parent = g
	local s = Instance.new("UIStroke") s.Color = hex("ffffff") s.Thickness = 4 s.Parent = t
	local o = p("Open_Neon", 10, 3.6, 41, front + 0.3, front + 0.6, hex("ff3b5c"), Enum.Material.Neon)
	local g2 = Instance.new("SurfaceGui") g2.Face = Enum.NormalId.Front g2.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g2.PixelsPerStud = 10 g2.MaxDistance = 400 g2.LightInfluence = 0 g2.Parent = o
	local t2 = t:Clone() t2.Text = "OPEN 24/7" t2.TextColor3 = hex("ffffff") t2.Font = Enum.Font.GothamBlack t2.Parent = g2 t2.UIStroke.Color = hex("8a0f25")
	p("Open_Cadre", 10.8, 4.4, 41, front, front + 0.3, hex("1d2440"))
end
-- 4
local st = L.Sol_Greybox:FindFirstChild("Street", true)
for _, p in L.FondEtRessaut:GetDescendants() do if p:IsA("BasePart") and p.Name == "Sol_Route" then p.Color = st.Color p.Material = st.Material p.MaterialVariant = st.MaterialVariant end end
-- 5
local function bb(i)
	if i:IsA("BasePart") then local h = i.Size / 2 return i.Position - h, i.Position + h end
	if i:IsA("Model") then local cf, s = i:GetBoundingBox() return cf.Position - s / 2, cf.Position + s / 2 end
	local lo, hi
	for _, d in i:GetDescendants() do if d:IsA("BasePart") then local a, b = d.Position - d.Size / 2, d.Position + d.Size / 2 lo = lo and lo:Min(a) or a hi = hi and hi:Max(b) or b end end
	return lo, hi
end
local C = {}
for _, spec in STORES do
	local w = L[spec[1]].Window
	local zs = w.Position.Z > 0 and 1 or -1
	table.insert(C, { x0 = w.Position.X - w.Size.X / 2 - 1, x1 = w.Position.X + w.Size.X / 2 + 1, z0 = math.min(zs * 64.4, w.Position.Z), z1 = math.max(zs * 64.4, w.Position.Z), store = L[spec[1]] })
end
local function inC(lo, hi)
	if not lo then return nil end
	for _, c in C do if hi.X > c.x0 and lo.X < c.x1 and hi.Z > c.z0 and lo.Z < c.z1 then return c end end
end
local n = 0
local function scan(folder)
	for _, it in folder:GetChildren() do
		if it:IsA("Folder") then scan(it)
		else local lo, hi = bb(it) if inC(lo, hi) then stash(it) n += 1 end end
	end
end
local fan = L.Marche:FindFirstChild("Fanions")
if fan then fan.Parent = nil end
scan(L.Marche) scan(L.Decor_Allonge) scan(L.Street_Zone1.Ambience)
if fan then
	fan.Parent = L.Marche
	for _, p in fan:GetChildren() do for _, c in C do if p.Position.X > c.x0 - 1 and p.Position.X < c.x1 + 1 then stash(p) n += 1 break end end end
end
for _, d in L:GetDescendants() do
	if d:IsA("Model") and d.Name:match("^Lamp") then local lo, hi = bb(d) if inC(lo, hi) then stash(d) n += 1 end end
end
for _, c in C do
	local S = c.store
	if S:FindFirstChild("Showcase") then stash(S.Showcase) n += 1 end
	if S:FindFirstChild("Decor") then for _, p in S.Decor:GetChildren() do local lo, hi = bb(p) if inC(lo, hi) then stash(p) n += 1 end end end
end
local function mv(m, x) local cf = m:GetBoundingBox() m:PivotTo(m:GetPivot() + Vector3.new(OX + x - cf.Position.X, 0, 0)) end
if L.Witnesses:FindFirstChild("NPC_Witness_Z1_01") then mv(L.Witnesses.NPC_Witness_Z1_01, 174) end -- mur à droite de la porte du Mini Mart
if L.Witnesses:FindFirstChild("NPC_Witness_Z1_02") then mv(L.Witnesses.NPC_Witness_Z1_02, 86) end -- mur à gauche de la porte du Kiosque
table.insert(report, n .. " objets rangés devant les vitres ; enseignes, affiches, murs de porte et fin de chaussée faits")
-- 6. Intérieur du Kiosque (relecture du Chef, 01/12) : il faisait « volume bleu nuit vide » derrière la grande vitre.
--    Murs crème et plinthe bleue, plafond blanc, plafonniers en néon blanc (PointLight 0,6 / 40), îlots et rayons du
--    fond en bois clair et bleu du Kiosque, 7 gondoles du Mini Mart au fond (hors emplacements de colis), petits
--    produits sur les îlots sans colis, bandeau jaune, panneau du fond, enseignes de rayon suspendues (pièces
--    opaques : un SurfaceGui derrière le verre ne s'affiche pas). Les pièces d'intérieur que le test des pièces cachées
--    avait rangées (avant les grandes vitres) sont remises depuis MapBackups.
do
	local K = L.PROTO_Z1_Kiosque
	local I = K.Interior
	for _, f in MB:GetChildren() do
		if f.Name == "2026-12-01_zone1_200x240_pieces_cachees" or f.Name == "2026-12-01_zone1_retouches_pieces_cachees" then
			for _, p in f:GetChildren() do
				local path = p:GetAttribute("_Parent") or ""
				if path:match("_PROTO_ZONE1_LONG%.PROTO_Z1_%a+%.Interior") then
					local parent = game
					for seg in string.gmatch(path, "[^%.]+") do if parent then parent = parent:FindFirstChild(seg) end end
					if parent and parent ~= game then p.Parent = parent p:SetAttribute("_Parent", nil) end
				end
			end
		end
	end
	for _, k in { "InnerWall_B", "InnerWall_L", "InnerWall_R" } do
		local w = I[k] w.Color = hex("f4efe6")
		local b = w:Clone() b.Name = k .. "_Plinthe" b:ClearAllChildren()
		b.Size = Vector3.new(w.Size.X + 0.02, 3, w.Size.Z + 0.02) b.CFrame = w.CFrame - Vector3.new(0, w.Size.Y / 2 - 1.5, 0) b.Color = hex("1f6fd6") b.Parent = I
	end
	I.Ceiling.Color = hex("ffffff")
	for _, d in I:GetChildren() do if d.Name:match("^CeilingLight") and d:IsA("BasePart") then d.Material = Enum.Material.Neon d.Color = Color3.new(1, 1, 1) local l = d:FindFirstChildWhichIsA("PointLight") if l then l.Brightness = 0.6 l.Range = 40 end end end
	local map = { ["5a3d2b"] = hex("c98a4b"), ["1d2747"] = hex("1f6fd6"), ["2b2b3a"] = hex("1d2440") }
	for _, m in { I.Ilots, I.Gondoles_Fond } do for _, p in m:GetDescendants() do if p:IsA("BasePart") then local t = map[p.Color:ToHex()] if t then p.Color = t end end end end
	for _, p in I.Ilots:GetDescendants() do if p:IsA("BasePart") and p.Name == "Ilot_Base" then p.Color = hex("2f7fe0") end end
	-- (gondoles copiées, produits des îlots et habillage haut : voir la session Map du 01/12, faits à la main en Edit)
end
-- 7. Arrière des magasins : les flancs (x 71,5 et 188,5) et les pelouses derrière les maisons se voient de la rue en
--    zoom maximum (test par rayons : 52 à 59 points sur 60). Flancs : bandeaux, enseigne peinte, descentes d'eau,
--    petites fenêtres ; côté sortie, quai de livraison (rideau, auvent, dalle, benne, palettes). Pelouses : 6 arbres
--    par côté. Dossier Arriere_Magasins (fait à la main en Edit le 01/12, 118 pièces et 12 arbres).
return table.concat(report, "\n")


-- ---------------------------------------------------------------- aides des magasins
-- Repere local d'un magasin : u = decalage en x depuis XC (est > 0), y = hauteur, d = profondeur depuis le plan de la facade (z = sg * (120 + d)).
-- sg = +1 : magasin NORD (MAMMOTH MART), la rue est du cote -z ; sg = -1 : magasin SUD (REX & CO.), la rue est du cote +z.
-- L'orientation propre de chaque piece n'est PAS miroir : les pieces tournees sont symetriques en u, ou ne servent que sur le magasin Sud (orbites).
local WEDGE_HIGH = 1           -- cote haut d'un WedgePart a plat : +Z (1) ou -Z (-1) ; mesure par detectWedge() hors DRY_RUN
local function detectWedge()
	local ok, res = pcall(function()
		local t = Instance.new("WedgePart")
		t.Anchored = true; t.Size = Vector3.new(2, 2, 2); t.CFrame = CFrame.new(0, 6000, 0); t.Parent = workspace
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { t }
		local a = workspace:Raycast(Vector3.new(0, 6010, 0.7), Vector3.new(0, -20, 0), rp)
		local b = workspace:Raycast(Vector3.new(0, 6010, -0.7), Vector3.new(0, -20, 0), rp)
		t:Destroy()
		if a and b then return a.Position.Y > b.Position.Y and 1 or -1 end
		return nil
	end)
	if ok and res then return res end
	return 1
end
if not DRY_RUN then WEDGE_HIGH = detectWedge() end
note(("coin (WedgePart) : cote haut a %sZ%s."):format(WEDGE_HIGH == 1 and "+" or "-", DRY_RUN and " (suppose, mesure hors DRY_RUN)" or " (mesure)"))

-- triangle rectangle plein, extrude sur x (epaisseur th), base a y0, sommet vertical (hauteur h) du cote zHigh
local function gable(parent, name, x, y0, zLow, zHigh, h, th, col, mat)
	local len = math.abs(zHigh - zLow)
	local zc = (zLow + zHigh) / 2
	local highPlus = zHigh > zLow
	local same = (highPlus and WEDGE_HIGH == 1) or ((not highPlus) and WEDGE_HIGH == -1)
	local cf = CFrame.new(x, y0 + h / 2, zc) * (same and CFrame.identity or CFrame.Angles(0, math.pi, 0))
	return mk(parent, name, 0, 0, 0, th, h, len, col, mat, { wedge = true, cf = cf })
end

local FRONT = { [1] = "Front", [-1] = "Back" }
local function newShop(sg)
	local S = { sg = sg }
	function S.z(d) return sg * (120 + d) end
	function S.p(parent, name, u, y, d, su, sy, sd, col, mat, o)
		o = o or {}
		local o2 = {}
		for k, v in o do o2[k] = v end
		o2.cf = CFrame.new(XC + u, y, sg * (120 + d)) * CFrame.Angles(0, math.rad(o.ry or 0), 0) * CFrame.Angles(math.rad(o.rx or 0), 0, math.rad(o.rz or 0))
		return mk(parent, name, 0, 0, 0, su, sy, sd, col, mat, o2)
	end
	-- dalle inclinee dans le plan (d, y) : du point (d1, y1) au point (d2, y2), epaisseur t posee AU-DESSUS de la ligne ; ext = longueur ajoutee
	function S.beam(parent, name, u, su, d1, y1, d2, y2, t, col, mat, ext, o)
		local dd, dy = d2 - d1, y2 - y1
		local L = math.sqrt(dd * dd + dy * dy)
		local nd, ny = -dy / L, dd / L
		if ny < 0 then nd, ny = -nd, -ny end
		local md, my = (d1 + d2) / 2 + nd * t / 2, (y1 + y2) / 2 + ny * t / 2
		local dirw = Vector3.new(0, dy, sg * dd).Unit
		local pos = Vector3.new(XC + u, my, sg * (120 + md))
		local o2 = {}
		for k, v in (o or {}) do o2[k] = v end
		o2.cf = CFrame.lookAt(pos, pos + dirw)
		return mk(parent, name, 0, 0, 0, su, t, L + (ext or 0), col, mat, o2)
	end
	-- pignon lateral (coin) entre deux profondeurs ; le sommet est du cote dHigh
	function S.gable(parent, name, u, y0, dLow, dHigh, h, th, col, mat)
		return gable(parent, name, XC + u, y0, sg * (120 + dLow), sg * (120 + dHigh), h, th, col, mat)
	end
	return S
end

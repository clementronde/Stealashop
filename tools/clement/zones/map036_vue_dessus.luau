--!nocheck
-- MAP-036 suite plan v2 (13/12) : LECTURE SEULE. Les « blocs blancs » et les navires qui paraissent coupes vus de dessus : un toit manque-t-il, voit-on l'interieur ?
-- Pour chaque magasin PNJ (tag NPCStore) : une grille de rayons verticaux de HAUT en BAS sur toute la boite de la salle (Bounds) ; on note ce que le rayon touche en premier.
--   TOIT       une piece visible (Transparency < 0,9) a plus de 10 studs de hauteur : le dessus est ferme ;
--   OUVERT     le premier objet touche est un sol ou un meuble a moins de 6 studs : on voit l'interieur du dessus (toit manquant) ;
--   RIEN       aucun toucher : trou jusqu'au vide.
-- Puis, pour les memes magasins, 40 rayons horizontaux a hauteur d'oeil (y = 5) de la rue vers le mur du fond, hors vitre : le premier toucher est-il un mur plein ? (les « blocs blancs » vus du sol sont des pieces
-- Neon ou SmoothPlastic blanches de plus de 20 studs : liste des grosses pieces claires visibles de la rue, par magasin).
-- Rien n'est ecrit, rien n'est cree. Garde DEV/LAB. Le rapport dit, par magasin : % TOIT, % OUVERT, % RIEN, plus les grosses pieces blanches ; l'executant joint les captures vue de dessus (camera Fixed, haut) et de face.
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[DESSUS] ARRET : ni le DEV ni le LAB."); return fin() end
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
if not map then note("[DESSUS] ARRET : Map absent."); return fin() end
local stores = {}
for _, m in Tags:GetTagged("NPCStore") do if m:IsDescendantOf(map) then stores[#stores + 1] = m end end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = false
local function firstVisible(from, dir, own)
	local ex = {}
	for _ = 1, 12 do
		rp.FilterDescendantsInstances = ex
		local r = workspace:Raycast(from, dir, rp)
		if not r then return nil end
		local i = r.Instance
		if i.Transparency >= 0.9 or i:IsDescendantOf(workspace.Terrain) or (i.Name == "Bounds") or (i.Name == "Window") or (i.Name:find("^Collision") ~= nil) or (i.Parent and i.Parent.Name == "Collision_Coque") then
			ex[#ex + 1] = i
		else return r end
	end
	return nil
end
for _, m in stores do
	local b = m:FindFirstChild("Bounds")
	if b and b:IsA("BasePart") then
		local c, s = b.Position, b.Size
		local nT, nO, nR, tot = 0, 0, 0, 0
		local open = {}
		for ix = 0, 11 do
			for iz = 0, 11 do
				local x = c.X - s.X / 2 + s.X * (ix + 0.5) / 12
				local z = c.Z - s.Z / 2 + s.Z * (iz + 0.5) / 12
				local r = firstVisible(Vector3.new(x, 400, z), Vector3.new(0, -800, 0))
				tot += 1
				if not r then nR += 1
				elseif r.Position.Y > 10 then nT += 1
				else nO += 1; if #open < 3 then open[#open + 1] = ("(%s ; %s) -> %s a y %s"):format(f1(x), f1(z), r.Instance.Name, f1(r.Position.Y)) end end
			end
		end
		note(("%s (zone %s) : dessus ferme %d %%, OUVERT %d %%, RIEN %d %% (%d rayons)%s"):format(m.Name, tostring(m:GetAttribute("Zone")), math.floor(100 * nT / tot), math.floor(100 * nO / tot), math.floor(100 * nR / tot), tot,
			#open > 0 and ("\n   ex. : " .. table.concat(open, " ; ")) or ""))
		-- grosses pieces claires
		local blancs = {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.5 and d.Size.Magnitude > 28 then
				local col = d.Color
				if col.R > 0.85 and col.G > 0.85 and col.B > 0.85 then blancs[#blancs + 1] = ("%s (%s x %s x %s, %s)"):format(d.Name, f1(d.Size.X), f1(d.Size.Y), f1(d.Size.Z), d.Material.Name) end
			end
		end
		if #blancs > 0 then note(("   grosses pieces blanches (a juger : bloc blanc ?) : %s"):format(table.concat(blancs, " ; "):sub(1, 700))) end
	end
end
note("[DESSUS] fin. Un magasin a plus de 5 % OUVERT : toit a poser, ou a juger si c'est voulu (vue de dessus seulement). Les navires : verifier les coques visibles par une capture d'en haut.")
return fin()

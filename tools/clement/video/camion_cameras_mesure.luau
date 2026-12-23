--!nonstrict
-- camion_cameras_mesure.luau : LECTURE SEULE. Caméras de la scène A du camion dans les zones 1 à 12 (choix de Clément, 23/12).
-- DEV ou LAB, Edit, jamais de Play. N'écrit rien, ne crée rien, ne bouge pas la caméra.
-- Lit les repères TruckSpawn vivants et ceux des zones rangées (ServerStorage/_ZonesAVenir/Zone_n/TruckSpawn_Repere),
-- donne la place des 4 caméras et dit quelles pièces gênent le trajet ou la vue.
-- Boîtes englobantes : une arche ou un grand maillage creux peut être signalé à tort ; à juger sur l'image.
local CS = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
assert(({ [131580149465482] = true, [97573431489081] = true })[game.PlaceId], "DEV ou LAB seulement")
assert(not game:GetService("RunService"):IsRunning(), "Edit seulement")

local UP = Vector3.new(0, 1, 0)
local COULOIR = Vector3.new(1, 0, 0) -- la rue va vers +X
local DROITE = COULOIR:Cross(UP) -- +Z
local ELAN = 200 -- fin de la course, toujours dans la rue du camion
-- { instant, oeil, cible, champ } ; oeil et cible : { le long de la rue, hauteur, côté } depuis la place du camion
local PLANS = {
	{ 1.25, { -46, 8.5, -10 }, { 10, 13.5, 0 }, 64 },
	{ 2.05, { -42, 9.5, -13 }, { -2, 11, -2 }, 60 },
	{ 2.45, { -39, 12, -14 }, { -6, 9.2, -3.5 }, 56 },
	{ 3.95, { -36, 11.5, -14 }, { -6, 9, -3.5 }, 53 },
}

local function trouve(zone: number)
	for _, i in CS:GetTagged("TruckSpawn") do
		if i:IsA("BasePart") and i:IsDescendantOf(workspace) and i:GetAttribute("Zone") == zone then
			return i.CFrame, i.Position.Y, workspace:FindFirstChild("Map"), "vivant"
		end
	end
	local range = ServerStorage:FindFirstChild("_ZonesAVenir")
	local dossier = range and range:FindFirstChild("Zone_" .. zone)
	local repere = dossier and dossier:FindFirstChild("TruckSpawn_Repere", true)
	if repere and repere:IsA("BasePart") then
		return repere.CFrame, repere.Position.Y, dossier, "rangé"
	end
	return nil
end

-- le segment a-b passe-t-il à moins de `marge` de la boîte de la pièce ?
local function touche(piece: BasePart, a: Vector3, b: Vector3, marge: number): boolean
	local p, q = piece.CFrame:PointToObjectSpace(a), piece.CFrame:PointToObjectSpace(b)
	local d, h = q - p, piece.Size / 2 + Vector3.one * marge
	local t0, t1 = 0, 1
	for _, axe in { "X", "Y", "Z" } do
		if math.abs(d[axe]) < 1e-6 then
			if math.abs(p[axe]) > h[axe] then return false end
		else
			local u, v = (-h[axe] - p[axe]) / d[axe], (h[axe] - p[axe]) / d[axe]
			t0, t1 = math.max(t0, math.min(u, v)), math.min(t1, math.max(u, v))
			if t0 > t1 then return false end
		end
	end
	return true
end

for zone = 1, 12 do
	local cf, y, racine, etat = trouve(zone)
	if not cf then
		print(string.format("[CAM] Zone_%d : PAS DE TruckSpawn", zone))
		continue
	end
	local place = Vector3.new(cf.Position.X, y, cf.Position.Z)
	local signe = if cf.LookVector:Dot(DROITE) >= 0 then 1 else -1 -- même côté que l'arrivée du camion
	local function P(o) return place + COULOIR * o[1] + UP * o[2] + DROITE * (o[3] * signe) end
	local oeil1 = P(PLANS[1][2])
	local depart = Vector3.new(oeil1.X - ELAN, place.Y + 14, place.Z)
	local chemin = { depart }
	local ligne = {}
	for _, plan in PLANS do
		local o, c = P(plan[2]), P(plan[3])
		table.insert(chemin, o)
		table.insert(ligne, string.format("%.2fs oeil %.1f,%.1f,%.1f cible %.1f,%.1f,%.1f", plan[1], o.X, o.Y, o.Z, c.X, c.Y, c.Z))
	end
	print(string.format("[CAM] Zone_%d (%s) camion %.1f,%.1f,%.1f cap %.2f,%.2f | %s", zone, etat, place.X, place.Y, place.Z, cf.LookVector.X, cf.LookVector.Z, table.concat(ligne, " | ")))
	-- les zones voisines comptent aussi : la course commence souvent dans la zone d'avant
	local racines = { racine }
	local range = ServerStorage:FindFirstChild("_ZonesAVenir")
	local avant = range and range:FindFirstChild("Zone_" .. (zone - 1))
	if avant then table.insert(racines, avant) end
	if etat == "rangé" and workspace:FindFirstChild("Map") then table.insert(racines, workspace.Map) end
	local trajet, vue = {}, {}
	for _, r in racines do
		for _, d in r:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.9 and d.Position.X + d.Size.Magnitude / 2 > depart.X and d.Position.X - d.Size.Magnitude / 2 < place.X then
				for n = 1, #chemin - 1 do
					if touche(d, chemin[n], chemin[n + 1], 2) then
						local nom = d:GetFullName():gsub("^Workspace%.Map%.", ""):gsub("^ServerStorage%._ZonesAVenir%.", "")
						trajet[nom] = math.min(trajet[nom] or 9, n)
					end
				end
				for n = 2, #chemin do
					if touche(d, chemin[n], place + UP * 7 - COULOIR * 8, 0) then
						local nom = d:GetFullName():gsub("^Workspace%.Map%.", ""):gsub("^ServerStorage%._ZonesAVenir%.", "")
						vue[nom] = true
					end
				end
			end
		end
	end
	local function dis(titre, t)
		local l = {}
		for nom, n in t do table.insert(l, nom .. (type(n) == "number" and (n == 1 and " (course)" or " (plan)") or "")) end
		table.sort(l)
		print(string.format("[CAM]   %s : %s", titre, #l == 0 and "libre" or (#l .. " -> " .. table.concat(l, " ; ", 1, math.min(#l, 8)))))
	end
	dis("trajet à moins de 2 studs", trajet)
	dis("vue sur le camion", vue)
end
print("[CAM] fin ; rien n'a été écrit")

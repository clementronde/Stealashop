-- Banc vigile-vitre (Cantin 17/12 tard : « quand on casse la vitrine, le vigile ne doit plus regarder vers la vitrine qui est
-- cassée, il doit continuer sa ronde comme d'habitude » ; Features.GuardRoundPastGlass, Guard/GlassMark.PastGlass). Harnais
-- de vol-simple-banc (vrai GuardService, ronde fluide, alerte, inspection, Notice). Magasin passé en zone 2 (en zone 1, sans
-- lampe, L-941). Les attentes ne lisent ni Config ni le code : angles et directions mesurés sur le vigile simulé.
--   pause       allumé, vitrine cassée : à aucune pause (ni pendant ses pivots) il n'est tourné vers la vitrine ; il lui
--               tourne le dos (vers l'intérieur), puis repart sur sa ronde
--   intacte     allumé, vitrine intacte, joueur au même endroit : la pause regarde la vitrine (la ronde d'avant)
--   pausecoupe  coupé (fichier), vitrine cassée : la pause regarde la vitrine (le symptôme, le code d'avant)
-- Chaque scénario imprime son trajet (points de pause) : run.sh vérifie que pause et intacte ont le même.
local ST = A193_SCENARIO
local ON = ST ~= "pausecoupe"
STORE_A:SetAttribute("Zone", 2)
STORE_B:SetAttribute("Zone", 2)
local function patrollerOf(store)
	local active = Workspace:FindFirstChild("ActiveGuards")
	local box = store:FindFirstChild("Bounds")
	for _, m in (if active then active:GetChildren() else {}) do
		local r = m:FindFirstChild("HumanoidRootPart")
		if r and m:GetAttribute("GuardPatrol") == true then
			local p = box.CFrame:Inverse() * r.Position
			if math.abs(p.X) <= box.Size.X / 2 + 0.5 and math.abs(p.Z) <= box.Size.Z / 2 + 0.5 then
				return m
			end
		end
	end
	return nil
end
local function flatUnit(v)
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else nil
end
local function angle(a, b)
	local u, v = flatUnit(a), flatUnit(b)
	if u == nil or v == nil then
		return nil
	end
	return math.deg(math.acos(math.clamp(u:Dot(v), -1, 1)))
end

local Mark = Guard._GlassMark
check(Mark ~= nil and Mark.PastGlass ~= nil, "G0 Guard/GlassMark.PastGlass chargé")
advance(3)
local model = patrollerOf(STORE_A)
check(model ~= nil, "G1 un vigile de ronde dans le magasin")
if model and Mark and Mark.PastGlass then
	local root = model:FindFirstChild("HumanoidRootPart")
	local win = STORE_A:FindFirstChild("Window")
	local P = thief(speedFor(40))
	if ST == "intacte" then
		local p = win.Position
		place(P, Vector3.new(p.X, 3, p.Z - 3), Vector3.new(0, 0, 1)) -- là où le casseur se tient (breakStore)
	else
		breakStore(P, STORE_A)
		check(win:GetAttribute("Broken") == true, "G2 vitrine cassée")
	end
	check(Mark.PastGlass(STORE_A) == (ON and ST ~= "intacte"), "G3 PastGlass " .. tostring(ON and ST ~= "intacte"))
	-- Échantillons toutes les 0,1 s pendant 9 s (la vitrine se refait à 10 s, NpcWindowRegen).
	local samples = {}
	for _ = 1, 90 do
		advance(0.1)
		table.insert(samples, { pos = root.Position, look = root.CFrame.LookVector, broken = win:GetAttribute("Broken") == true })
	end
	-- Pauses : suites d'échantillons immobiles (moins de 0,05 stud entre deux), suivies d'un départ.
	local pauses = {}
	local current = nil
	for i = 2, #samples do
		local still = (samples[i].pos - samples[i - 1].pos).Magnitude < 0.05
		if still then
			current = current or { from = i, to = i }
			current.to = i
		elseif current then
			table.insert(pauses, current)
			current = nil
		end
	end
	local trail = {}
	local minWindow, maxWindow = math.huge, 0
	for _, pause in pauses do
		local at = samples[pause.to].pos
		table.insert(trail, string.format("(%.0f,%.0f)", at.X, at.Z))
		for i = pause.from, pause.to do
			local s = samples[i]
			local a = angle(s.look, win.Position - s.pos)
			if a then
				minWindow = math.min(minWindow, a)
				maxWindow = math.max(maxWindow, a)
			end
		end
	end
	print(string.format("  mesure trajet %s", table.concat(trail, " ")))
	print(string.format("  mesure %s : %d pause(s), angle à la vitrine mini %.1f°, maxi %.1f°", ST, #pauses, minWindow, maxWindow))
	check(#pauses >= 2, "G4 la ronde continue : au moins 2 pauses suivies d'un départ en 9 s (" .. #pauses .. ")")
	local brokenAll = true
	for _, pause in pauses do
		brokenAll = brokenAll and (ST == "intacte" or samples[pause.to].broken)
	end
	check(brokenAll, "G5 la vitrine reste cassée pendant les pauses mesurées")
	if ST == "pause" then
		check(minWindow > 45, string.format("G6 jamais tourné vers la vitrine cassée à la pause, pivots compris (angle mini %.1f° > 45°)", minWindow))
		check(maxWindow >= 175, string.format("G7 à la pause, il tourne le dos à la vitrine (angle maxi %.1f° ≥ 175°)", maxWindow))
	else
		check(minWindow <= 2, string.format("G6 %s : tourné vers la vitrine à la pause (angle mini %.1f° ≤ 2°)", ST, minWindow))
	end
	local notice = Guard._Notices[model]
	local insp = Guard._Inspections[model]
	check((notice == nil or notice.phase == "Idle") and (insp == nil or insp.phase == "Idle"), "G8 ni repérage ni inspection (joueur hors du cône)")
	check(chaserOf(P) == nil, "G9 pas de poursuite")
	check(not logHas("il se tourne vers elle (GuardInspect)"), "G10 aucun regard Guard/Inspect sur le bruit")
end
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

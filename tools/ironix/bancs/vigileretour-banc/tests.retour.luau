-- Banc vigileretour (Cantin 18/12 : « si l'item qu'il pourchassait est arrivé dans la safe zone, tu le fais marcher pendant
-- 3 secondes vers son magasin, ensuite un fondu de disparition, et tu le téléportes directement dans son magasin » ; bug : revenu
-- voler dans le même magasin, le vigile encore dans le couloir le pourchassait depuis le couloir). Features.GuardSafeReturnFade
-- / …Dev, Config/Guards.SafeReturn, Guard/SafeReturn. Harnais du banc gracefilm (vrai GuardService, vrai CarryService, ronde
-- de jour). Collé après les aides de tests.a249.luau et tests.luau d'a193. Attentes en littéraux. Scénarios : voir run.sh.
local ST = A193_SCENARIO
local ON = VR_ON == true
local BASE = if string.sub(ST, -5) == "coupe" then string.sub(ST, 1, -6) else ST
local FeaturesCfg = sharedModule("Config/Features")
local GuardsCfg = sharedModule("Config/Guards")

local function fmtn(v)
	return if type(v) == "number" then string.format("%.3f", v) else tostring(v)
end

check(FeaturesCfg.GuardSafeReturnFade == ON and FeaturesCfg.GuardSafeReturnFadeDev == ON,
	"U0 GuardSafeReturnFade et …Dev " .. (if ON then "à true (fichier)" else "à false (copie du banc)"))
check(type(GuardsCfg.SafeReturn) == "table" and GuardsCfg.SafeReturn.WalkTime == 3 and GuardsCfg.SafeReturn.FadeOut == 0.4
	and GuardsCfg.SafeReturn.FadeIn == 0.4, "U1 Guards.SafeReturn : 3 s de marche, fondus 0,4 s et 0,4 s")
print("  harnais : ChaseOnTake", FeaturesCfg.ChaseOnTake, "SingleChaser", FeaturesCfg.SingleChaser, "GuardDayPatrol", FeaturesCfg.GuardDayPatrol)
check(FeaturesCfg.ChaseOnTake == true and FeaturesCfg.SingleChaser == true and FeaturesCfg.GuardDayPatrol == true,
	"U2 harnais : ChaseOnTake, SingleChaser et ronde de jour allumés (comme dans le jeu)")

local BOX = STORE_A:FindFirstChild("Bounds")
local CENTER = BOX.Position
local SPAWN = STORE_A:FindFirstChild("Floor"):FindFirstChild("GuardSpawn").WorldPosition
local SAFE_SPOT = Vector3.new(0, 3, 0) -- zone safe : x < 25
local CORRIDOR = Vector3.new(CENTER.X + 30, 3, CENTER.Z - BOX.Size.Z / 2 - 12)

local function inStore(position)
	local p = BOX.CFrame:Inverse() * position
	return math.abs(p.X) <= BOX.Size.X / 2 + 0.5 and math.abs(p.Z) <= BOX.Size.Z / 2 + 0.5
end
local function flatDist(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
local function patrollerOf(store)
	local active = Workspace:FindFirstChild("ActiveGuards")
	for _, m in (if active then active:GetChildren() else {}) do
		local r = m:FindFirstChild("HumanoidRootPart")
		if r and m:GetAttribute("GuardPatrol") == true and inStore(r.Position) then
			return m
		end
	end
	return nil
end
-- Une pièce visible du vigile (pas le HumanoidRootPart) : sa transparence suit le fondu.
local function skinOf(model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.5 then
			return d
		end
	end
	return nil
end
-- Première ligne du journal du serveur qui contient `pattern`, après l'heure `after` : son heure, ou nil.
local function logAt(pattern, after)
	for _, line in LOG do
		if line.t >= (after or -math.huge) and string.find(line.text, pattern, 1, true) then
			return line.t
		end
	end
	return nil
end
local itemCount = 0
-- Le voleur prend un objet de STORE_A (dans le magasin, objet porté d'office comme à la fin du film).
local function take(P)
	ensureOpen(P, STORE_A)
	place(P, Vector3.new(CENTER.X, 3, CENTER.Z))
	itemCount += 1
	local item = sharedModule("Config/Items").ByZone[1].Common[1]
	local Heist = serverModule("StoreHeistService")
	local storeId = Heist.GetStoreId(STORE_A) or STORE_A.Name
	local payload = { Kind = "NPCItem", ItemId = item.Id, Rarity = "Common", Zone = 1, StoreId = storeId,
		SlotId = string.format("%s/%02d", storeId, itemCount), Luck = 1 }
	local took = Carry.StartCarry(P, payload) == true
	flush()
	return took
end

-- Vol, fuite dans le couloir jusqu'à ce que le vigile soit loin de son magasin (au moins 60 studs), puis fin de poursuite :
-- `how` = "safe" (le voleur entre en zone safe) ou "lost" (il perd l'objet dans le couloir). Renvoie le modèle du vigile
-- et l'heure de l'abandon, ou nil.
local function chaseAway(P, how)
	check(take(P), "A1 objet porté (vol dans le 1er magasin)")
	place(P, CORRIDOR, Vector3.new(1, 0, 0))
	walk(P, FAR)
	local model, root = nil, nil
	local t0 = now()
	while now() - t0 < 8 do
		advance(FRAME)
		local m, r = chaserOf(P)
		if m then
			model, root = m, r
		end
		if root and flatDist(root.Position, SPAWN) >= 60 then
			break
		end
	end
	check(model ~= nil and root ~= nil and flatDist(root.Position, SPAWN) >= 60 and #CATCHES == 0,
		"A2 poursuivi dans le couloir, vigile à 60 studs ou plus de son magasin, pas attrapé ("
		.. (if root then string.format("%.0f studs", flatDist(root.Position, SPAWN)) else "pas de vigile") .. ")")
	if model == nil then
		return nil, nil
	end
	local tEnd = now()
	if how == "none" then
		stop(P)
	elseif how == "safe" then
		place(P, SAFE_SPOT, Vector3.new(-1, 0, 0))
		stop(P)
	else
		stop(P)
		if Carry.IsCarrying(P) then
			Carry.Fail(P, "Test")
		end
	end
	return model, tEnd
end

-- Suivi image par image du vigile `model` pendant `seconds` s : transparence de sa peau, position, ronde.
local function follow(model, seconds)
	local skin = skinOf(model)
	local base = if skin then skin.Transparency else nil
	local rec = { skin = skin, base = base, firstFadeT = nil, firstFadePos = nil, maxT = 0, gone = false, frames = {} }
	local t0 = now()
	while now() - t0 < seconds do
		advance(FRAME)
		if model.Parent == nil then
			rec.gone = true
			break
		end
		local root = model:FindFirstChild("HumanoidRootPart")
		local tr = if skin then skin.Transparency else 0
		if base and rec.firstFadeT == nil and tr > base + 0.01 then
			rec.firstFadeT = now()
			rec.firstFadePos = root.Position
		end
		rec.maxT = math.max(rec.maxT, tr)
		table.insert(rec.frames, { t = now(), tr = tr, pos = root.Position, patrol = model:GetAttribute("GuardPatrol") == true })
	end
	return rec
end

if BASE == "safe" then
	advance(3)
	check(patrollerOf(STORE_A) ~= nil, "S0 un vigile de ronde dans le 1er magasin")
	local P = thief(speedFor(40))
	local model, tEnd = chaseAway(P, "safe")
	if model then
		local rec = follow(model, 12)
		local tGive = logAt("zone safe", tEnd)
		local tRet = logAt("rentre en marchant", tEnd)
		local tOut = logAt("s'efface en 0.4 s (zone safe", tEnd)
		local tIn = logAt("réapparaît dans STORE_Z1_Superette", tEnd)
		local tRound = if tIn then logAt("fait sa ronde dans STORE_Z1_Superette", tIn) else nil
		local last = rec.frames[#rec.frames]
		print(string.format("  mesure %s : abandon %s, marche %s, fondu %s, réapparu %s, ronde %s (depuis la fin) ; marche → fondu %s s",
			ST, fmtn(tGive and tGive - tEnd), fmtn(tRet and tRet - tEnd), fmtn(tOut and tOut - tEnd), fmtn(tIn and tIn - tEnd),
			fmtn(tRound and tRound - tEnd), fmtn(tRet and tOut and tOut - tRet)))
		check(tGive ~= nil and tRet ~= nil, "S1 abandon pour la zone safe, puis retour à pied (essoufflement gardé)")
		check(not logHas("fait demi-tour"), "S2 aucun demi-tour")
		if ON then
			check(logHas("en zone safe, il rentre 3 s à pied puis chez lui par fondu"), "S3 journal : retour par fondu annoncé")
			check(tRet and tOut and tOut - tRet >= 2.95 and tOut - tRet <= 3.15,
				"S4 il marche 3 s vers son magasin avant le fondu (" .. fmtn(tRet and tOut and tOut - tRet) .. " s)")
			check(rec.firstFadePos ~= nil and not inStore(rec.firstFadePos) and flatDist(rec.firstFadePos, SPAWN) >= 20,
				"S5 le fondu commence dans le couloir, loin de son magasin ("
				.. (if rec.firstFadePos then string.format("%.0f studs", flatDist(rec.firstFadePos, SPAWN)) else "pas de fondu") .. ")")
			check(rec.maxT >= 0.999, "S6 effacé tout à fait (transparence max " .. string.format("%.3f", rec.maxT) .. ")")
			check(tOut and tIn and tIn - tOut >= 0.38 and tIn - tOut <= 0.45, "S7 fondu de disparition en 0,4 s (" .. fmtn(tOut and tIn and tIn - tOut) .. " s)")
			check(tIn and tRound and tRound - tIn >= 0.38 and tRound - tIn <= 0.45, "S8 réapparition en 0,4 s, puis sa ronde (" .. fmtn(tIn and tRound and tRound - tIn) .. " s)")
			-- Position à la réapparition : la première image après tIn.
			local atIn = nil
			for _, f in rec.frames do
				if tIn and f.t >= tIn then
					atIn = f
					break
				end
			end
			check(atIn ~= nil and inStore(atIn.pos) and flatDist(atIn.pos, SPAWN) <= 1.5,
				"S9 réapparu à son GuardSpawn, dans son magasin (" .. (if atIn then string.format("%.2f studs", flatDist(atIn.pos, SPAWN)) else "?") .. ")")
			check(not rec.gone and model.Parent ~= nil and last.patrol and inStore(last.pos) and rec.skin and math.abs(rec.skin.Transparency - rec.base) < 1e-6,
				"S10 le même vigile, visible comme avant, fait sa ronde dans son magasin")
			check(patrollerOf(STORE_A) == model, "S11 c'est lui le vigile de ronde du magasin")
		else
			check(not logHas("par fondu"), "S3 coupé : pas de retour par fondu")
			local at = nil
			for _, f in rec.frames do
				if tRet and f.t >= tRet + 3.6 then
					at = f
					break
				end
			end
			check(at ~= nil and math.abs(at.tr - rec.base) < 1e-6 and not inStore(at.pos),
				"S4 coupé : 3,6 s après le début du retour, toujours visible dans le couloir (retour à pied d'avant)")
		end
	end
elseif BASE == "retour" then
	advance(3)
	check(patrollerOf(STORE_A) ~= nil, "R0 un vigile de ronde dans le 1er magasin")
	local P = thief(speedFor(40))
	local first, tEnd = chaseAway(P, "safe")
	if first then
		-- Il revient aussitôt (pendant l'essoufflement du vigile, encore dans le couloir) et vole un autre objet.
		advance(0.5)
		local firstRoot = first:FindFirstChild("HumanoidRootPart")
		check(not inStore(firstRoot.Position), "R1 le premier vigile est encore dans le couloir")
		if Carry.IsCarrying(P) then
			Carry.Fail(P, "Test")
			advance(FRAME)
		end
		check(take(P), "R2 second vol dans le même magasin")
		local tSteal = now()
		place(P, CORRIDOR, Vector3.new(1, 0, 0)) -- il ressort (ChaseOnStoreExit : le vigile part à la sortie)
		local chaser, startPos = nil, nil
		while now() - tSteal < 3 do
			advance(FRAME)
			local m, r = chaserOf(P)
			if m then
				chaser = m
				startPos = r.Position
				break
			end
		end
		print(string.format("  mesure %s : vigile parti %s s après le vol, depuis %s (%s studs du GuardSpawn) ; le même qu'avant : %s",
			ST, fmtn(chaser and now() - tSteal), if startPos then (if inStore(startPos) then "le magasin" else "le couloir") else "?",
			if startPos then string.format("%.0f", flatDist(startPos, SPAWN)) else "?", tostring(chaser == first)))
		check(chaser ~= nil, "R3 un vigile part pour le second vol")
		if ON then
			check(chaser ~= first and startPos ~= nil and inStore(startPos) and flatDist(startPos, SPAWN) <= 6,
				"R4 il part du magasin (au GuardSpawn), pas du couloir : pas le vigile qui rentrait")
			check(not logHas("fait demi-tour pour"), "R5 aucun demi-tour depuis le couloir")
			-- Le premier finit son retour : fondu, chez lui, et c'est lui qui tourne dans le magasin (l'autre poursuit).
			stop(P)
			place(P, Vector3.new(CENTER.X, 3, CENTER.Z))
			advance(6)
			-- Le premier finit son retour par fondu : il reprend la ronde, ou, si l'autre (rentré avant lui) la fait déjà, il
			-- disparaît après son fondu ; jamais revu dans le couloir. Un vigile tourne dans le magasin.
			local backHome = first.Parent ~= nil and first:GetAttribute("GuardPatrol") == true and inStore(firstRoot.Position)
			local goneFaded = first.Parent == nil and logHas("parti (rentré chez lui par fondu (zone safe))")
			check(logHas("s'efface en 0.4 s (zone safe") and (backHome or goneFaded) and patrollerOf(STORE_A) ~= nil,
				"R6 le premier vigile finit son retour par fondu (ronde, ou disparu si l'autre la fait) ; un vigile tourne dans le magasin")
		else
			check(chaser == first and startPos ~= nil and not inStore(startPos) and flatDist(startPos, SPAWN) >= 20,
				"R4 coupé : le vigile qui rentrait fait demi-tour depuis le couloir (le bug d'avant)")
			check(logHas("fait demi-tour pour"), "R5 coupé : journal du demi-tour")
		end
	end
elseif BASE == "pousse" then
	-- Play de Cantin (18/12, zone 6) : le vigile entre dans la zone safe (course jusqu'à la ligne) avant que la position du
	-- voleur reçue par le serveur n'y soit : « abandonne … (vigile poussé en zone safe) ». Le voleur, arrêté juste avant la
	-- ligne côté couloir, voit le vigile pendant tout son retour.
	advance(3)
	local P = thief(speedFor(40))
	local model, tEnd = chaseAway(P, "none")
	if model then
		local root = model:FindFirstChild("HumanoidRootPart")
		place(P, Vector3.new(29, 3, 0), Vector3.new(-1, 0, 0)) -- couloir : x > 25
		root.CFrame = CFrame.new(Vector3.new(20, root.Position.Y, 0)) -- zone safe : x < 25, à 10 studs du voleur
		local tPush = now()
		local rec = follow(model, 9)
		local tRet = logAt("rentre en marchant", tPush)
		local tOut = logAt("s'efface en 0.4 s (zone safe", tPush)
		local tIn = logAt("réapparaît dans STORE_Z1_Superette", tPush)
		print(string.format("  mesure %s : poussé → marche %s, fondu %s, réapparu %s ; marche → fondu %s s", ST,
			fmtn(tRet and tRet - tPush), fmtn(tOut and tOut - tPush), fmtn(tIn and tIn - tPush), fmtn(tRet and tOut and tOut - tRet)))
		check(logHas("abandonne Thief") and logHas("(vigile poussé en zone safe)"), "P1 abandon « vigile poussé en zone safe », voleur encore dans le couloir")
		check(logHas("vigile en zone safe, il rentre 3 s à pied puis chez lui par fondu"), "P2 ce retour est marqué « par fondu »")
		check(tRet and tOut and tOut - tRet >= 2.95 and tOut - tRet <= 3.15,
			"P3 3 s de marche puis le fondu, sans attendre d'être hors de vue (" .. fmtn(tRet and tOut and tOut - tRet) .. " s)")
		check(not logHas("il attend d'être hors de vue"), "P4 aucun fondu retenu parce qu'un joueur le voit")
		check(tIn ~= nil and model.Parent ~= nil and model:GetAttribute("GuardPatrol") == true and inStore(model.HumanoidRootPart.Position),
			"P5 téléporté chez lui : réapparu dans son magasin, il fait sa ronde")
	end
elseif BASE == "autre" then
	advance(3)
	local P = thief(speedFor(40))
	local model, tEnd = chaseAway(P, "lost")
	if model then
		local rec = follow(model, 6)
		local tGive = logAt("portage fini", tEnd)
		local tRet = logAt("rentre en marchant", tEnd)
		local at = nil
		for _, f in rec.frames do
			if tRet and f.t >= tRet + 3.6 then
				at = f
				break
			end
		end
		print(string.format("  mesure %s : abandon %s, marche %s (depuis la fin)", ST, fmtn(tGive and tGive - tEnd), fmtn(tRet and tRet - tEnd)))
		check(tGive ~= nil and tRet ~= nil, "O1 abandon (objet perdu dans le couloir), puis retour à pied")
		check(not logHas("par fondu") and not logHas("réapparaît"), "O2 pas de retour par fondu hors zone safe")
		check(at ~= nil and math.abs(at.tr - rec.base) < 1e-6 and not inStore(at.pos),
			"O3 3,6 s après le début du retour : toujours visible dans le couloir (retour à pied d'avant)")
	end
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

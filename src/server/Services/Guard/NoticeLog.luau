--!strict
-- Guard/NoticeLog (serveur, Cantin 06/12 : « prépare […] des logs temporaires qui permettent de retrouver aussi un
-- passage manqué […] si je te dis "au deuxième passage, la lumière m'a touché mais le vigile n'a pas réagi", je veux
-- que tu puisses me dire si le serveur m'a vu, si un obstacle lui cachait la vue ou si le passage est tombé entre deux
-- contrôles ») : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Relevé TEMPORAIRE de la
-- détection du vigile de ronde de jour, en Studio et dans les jeux DEV et TEST seulement, allumé par
-- workspace:SetAttribute("GuardNoticeLog", true) côté serveur (Shared/GuardNoticeCourse.Attribute) ; attribut absent :
-- On() rend un booléen gardé (suivi par un signal), GuardService ne calcule rien de plus.
--
-- Une ligne par contrôle (Alert.ScanInterval) et par joueur à moins de Alert.Range + EXTRA studs de la lentille :
--   [GuardNotice] <s> P<passage> <joueur> <vigile> d=<studs> bord=<degrés> cône=oui|non vu=oui|oui(balayage)|non[…]
--       de=(x,z) à=(x,z) entre2=oui|non jauge=<0 à 1> état=<état>
--   <s>       secondes depuis le début du relevé (heure du serveur : la même base que [GuardNoticeClient]) ;
--   bord      écart au bord du cône que le serveur teste, en degrés (négatif : dedans ; Shared/GuardLightCone.Edge) ;
--   cône      le point reçu est dans ce cône (marge du corps comprise avec GuardConeMatch) ;
--   vu        dans le cône et un rayon libre (torse, genou ou tête) ; « (balayage) » : grâce à un sous-contrôle entre
--             les deux points ; non[torse>Objet; genou>Objet; tête>Objet] : dans le cône mais chaque rayon arrêté par
--             l'objet nommé (nom complet) ; non[pas contrôlé : raison] : le serveur ne teste pas ce joueur (hors du
--             volume Bounds du magasin, déjà poursuivi, cinématique d'ouverture, invisible, tutoriel, grâce) ;
--   de, à     position du joueur au contrôle précédent et à celui-ci ;
--   entre2    le trajet entre les deux coupe le cône alors qu'aucun des deux points n'y est (passage tombé entre deux
--             contrôles ; rattrapé par le balayage quand vu=oui(balayage)) ;
--   état      Patrol, Watch (jauge de ce joueur pas vide), Notice, Trot, Inspect, Call (« ! », avant l'élan), Chase, ou
--             l'état du vigile hors ronde (Catch, Tired, Return…).
-- Un joueur pas contrôlé parce qu'il est hors du magasin n'a de ligne que s'il est dans le cône.
-- Cantin 07/12 (Features.GuardConeEdgeFix) : en fin de ligne, « [seuil] » pour un joueur contrôlé sur le seuil du magasin
-- (hors de Bounds, Guard/DayAlert.AtSill) et « [marge de portée] » quand le point compté n'est dans le cône que grâce à
-- Guards.ConeMatch.RangeMargin ; le résumé les compte (« au seuil N, grâce à la marge de portée N ») quand il y en a.
-- Événements : [GuardNotice] <s> P<n> <joueur> <vigile> >>> REPÉRÉ | TROT | PERDU DE VUE | INSPECTION | « ! » POURSUITE …
-- Passages : le joueur change de passage en marchant sur un repère « départ N » (Shared/GuardNoticeCourse), ou tout
-- seul quand PAUSE s ont passé sans aucun contrôle dans le cône après un passage qui en avait ; le numéro est posé en
-- attribut du Player (GuardNoticePass) pour le relevé du client. À chaque changement, une ligne de résumé :
--   [GuardNotice] résumé P<n> <joueur> : durée, cône dessiné (estimé par le serveur : pose affichée, sans marge), contrôles,
--       dans le cône serveur, vus, cachés (par quoi), entre deux points (rattrapés), hors magasin, déclenchements.
--
-- API :
--   NoticeLog.On() -> boolean
--   NoticeLog.Controls(model, label, eye, look, threeD, now, info)   un contrôle de ronde (GuardService._AlertTick)
--       info : { tested = { [Player]: Result }, skip = { [Player]: string }, fill = (player) -> number,
--                state = (player) -> string, blockers = (player, from, to) -> string, sees = (player, from, to) -> boolean }
--   NoticeLog.Quiet(model, label, eye, look, threeD, now, state)     hors ronde (« ! », poursuite…) : lignes sans contrôle
--   NoticeLog.Event(player, label, text)                             un déclenchement (compté par mot-clé)
-- Relecture : workspace:SetAttribute("GuardNoticeDump", N) réécrit d'un bloc les lignes gardées du passage N (au plus
-- STORE_MAX lignes gardées en tout depuis le début du relevé), pour les lire à la fin de la sortie.
-- Cantin 07/12 (Features.GuardStateReadable : « je passe devant SALE, puis je me cache derrière BREAKFAST […] vérifie ce
-- qui coupe la vue et d'où vient la lumière qui reste visible au sol ») : allumé, le relevé dit en plus, par joueur :
--   … état=<état> signe=<Seen|Searching|GaveUp|Chase|->     en fin de chaque ligne de contrôle : l'état posé pour CE joueur
--   [GuardNotice] <s> P<n> <joueur> <vigile> >>> ÉTAT <état> : <pourquoi> [; son de détection joué | son non rejoué
--       (réarmement : encore N s)]                           à chaque changement d'état (Guard/Readable)
--   [GuardNotice] <s> P<n> <joueur> <vigile> LUMIÈRE (dans le cône, pas vu) : lentille à H studs du sol ; sol sous ses
--       pieds : coupé par <objet> (dessus à H studs…) | joignable… ; sol autour : N éclairé(s) directement ; tache
--       dessinée (estimée) : SUR LUI | pas sur lui ; lampe : SpotLight… ; lumières du décor à sa portée : N (…)
--       toutes les LIGHT_EVERY s tant que le joueur est dans le cône sans être vu (Guard/LightDiag) ; la ligne de contrôle
--       juste au-dessus nomme l'objet qui arrête chaque rayon de vue (torse, genou, tête) ;
--   [GuardNotice] résumé P<n> <joueur> (états) : Seen N, Searching N, GaveUp N, Chase N ; son joué N fois, retenu N fois ;
--       lumière : N relevé(s), sol éclairé directement N, tache estimée sur lui N.
-- Le parcours passe à deux repères (Shared/GuardNoticeCourse) : 1, le départ, devant SALE ; 2, la cachette, derrière BREAKFAST.
--   NoticeLog.State(player, label, sign, detail)                     un changement d'état (Guard/Readable)
--   NoticeLog.Cue(player, played)                                    un son de détection joué ou retenu

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local GuardLightCone = require(Shared.GuardLightCone) :: any
local Course = require(Shared.GuardNoticeCourse) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any
-- Cantin 07/12 (Features.GuardStateReadable) : états par joueur (Guard/Readable) et lumière au sol (Guard/LightDiag),
-- lus pour le relevé seulement. Absents (arbre plus ancien) : le relevé d'avant.
local function helper(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local Readable = helper("Readable")
local LightDiag = helper("LightDiag")

local LIGHT_EVERY = 0.5 -- une ligne LUMIÈRE par joueur et par vigile, au plus à ce rythme (s)
local EXTRA = 10 -- lignes jusqu'à Alert.Range + ceci de la lentille (studs)
local PAUSE = 5 -- passage suivant après ce temps sans contrôle dans le cône (s)
local START_RADIUS = 3 -- sur un repère de départ à cette distance (studs)
local STEP = 0.5 -- pas du contrôle « entre deux points » du relevé (studs)
local MAX_DT = 0.3 -- temps compté par contrôle, au plus (s)
local STORE_MAX = 8000 -- lignes gardées pour la relecture d'un passage, au plus

type Pass = {
	number: number,
	auto: boolean,
	startedAt: number, -- s du relevé
	lastConeAt: number, -- os.clock du dernier contrôle dans le cône (serveur ou dessiné)
	active: boolean, -- au moins un contrôle dans le cône
	onStart: number?, -- repère de départ sous ses pieds
	controls: number,
	inCone: number,
	seen: number,
	hidden: number,
	between: number,
	caught: number,
	outside: number,
	drawn: number,
	sill: number, -- contrôles sur le seuil du magasin (Cantin 07/12)
	reach: number, -- contrôles dans le cône grâce à la marge de portée
	events: { [string]: number },
	blockers: { [string]: number },
	-- Cantin 07/12 (Features.GuardStateReadable) : états posés pour ce joueur, sons de détection, relevés de lumière.
	states: { [string]: number },
	cues: number, -- sons de détection joués
	rearms: number, -- sons retenus par le réarmement
	lights: number, -- lignes LUMIÈRE (dans le cône, pas vu)
	lightFeet: number, -- dont : sol sous ses pieds éclairé directement par la lampe
	lightPatch: number, -- dont : tache dessinée (estimée) sur lui
}
type Prev = { position: Vector3, at: number, inCone: boolean }

local NoticeLog = {}

local allowed = Course.Allowed() == true
local on = false
local startAt = 0
local markers: { any }? = nil
local markersAt = -math.huge
local passes: { [Player]: Pass } = {}
local prevs: { [any]: { [Player]: Prev } } = setmetatable({}, { __mode = "k" }) :: any
local quietAt: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any
local lightAt: { [any]: { [Player]: number } } = setmetatable({}, { __mode = "k" }) :: any -- dernière ligne LUMIÈRE par vigile et par joueur
-- Lignes gardées par passage (au plus STORE_MAX en tout), pour les réécrire à la demande (attribut DumpAttribute).
local stored: { [number]: { string } } = {}
local storedCount = 0

local function say(pass: number, text: string)
	print(text)
	if storedCount < STORE_MAX then
		local list = stored[pass]
		if list == nil then
			list = {}
			stored[pass] = list
		end
		table.insert(list, text)
		storedCount += 1
	end
end

local function stamp(): number
	return Workspace:GetServerTimeNow() - startAt
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function newPass(number: number, auto: boolean): Pass
	return {
		number = number,
		auto = auto,
		startedAt = stamp(),
		lastConeAt = os.clock(),
		active = false,
		onStart = nil,
		controls = 0,
		inCone = 0,
		seen = 0,
		hidden = 0,
		between = 0,
		caught = 0,
		outside = 0,
		drawn = 0,
		sill = 0,
		reach = 0,
		events = {},
		blockers = {},
		states = {},
		cues = 0,
		rearms = 0,
		lights = 0,
		lightFeet = 0,
		lightPatch = 0,
	}
end

local function summary(player: Player, pass: Pass)
	if pass.controls == 0 and next(pass.events) == nil and next(pass.states) == nil then
		return
	end
	local hiddenBy = {}
	for name, count in pass.blockers do
		table.insert(hiddenBy, `{name} ×{count}`)
	end
	table.sort(hiddenBy)
	local events = {}
	for _, key in { "REPÉRÉ", "TROT", "PERDU DE VUE", "INSPECTION", "« ! »" } do
		table.insert(events, `{key} {pass.events[key] or 0}`)
	end
	say(pass.number, string.format(
		"[GuardNotice] résumé P%d%s %s : durée %.1f s ; cône dessiné (estimé par le serveur) %.2f s ; contrôles %d, dans le cône serveur %d, vus %d, cachés %d%s, entre deux points %d (rattrapés par le balayage %d), hors magasin dans le cône %d%s ; déclenchements : %s",
		pass.number,
		if pass.auto then " (auto)" else "",
		player.Name,
		stamp() - pass.startedAt,
		pass.drawn,
		pass.controls,
		pass.inCone,
		pass.seen,
		pass.hidden,
		if #hiddenBy > 0 then " (" .. table.concat(hiddenBy, ", ") .. ")" else "",
		pass.between,
		pass.caught,
		pass.outside,
		if pass.sill > 0 or pass.reach > 0 then string.format(", au seuil %d, grâce à la marge de portée %d", pass.sill, pass.reach) else "",
		table.concat(events, ", ")
	))
	-- Cantin 07/12 (Features.GuardStateReadable) : une seconde ligne, seulement s'il y a eu des états ou des relevés de lumière.
	if next(pass.states) ~= nil or pass.lights > 0 then
		local states = {}
		for _, key in { "Seen", "Searching", "GaveUp", "Chase" } do
			table.insert(states, `{key} {pass.states[key] or 0}`)
		end
		say(pass.number, string.format(
			"[GuardNotice] résumé P%d %s (états) : %s ; son de détection joué %d fois, retenu par le réarmement %d fois ; lumière (dans le cône, pas vu) : %d relevé(s), sol sous ses pieds éclairé directement par la lampe %d, tache dessinée (estimée) sur lui %d",
			pass.number, player.Name, table.concat(states, ", "), pass.cues, pass.rearms, pass.lights, pass.lightFeet, pass.lightPatch))
	end
end

local function setPass(player: Player, number: number, auto: boolean): Pass
	local old = passes[player]
	if old then
		summary(player, old)
	end
	local pass = newPass(number, auto)
	passes[player] = pass
	pcall(function()
		player:SetAttribute(Course.PassAttribute, number)
	end)
	say(number, string.format("[GuardNotice] %.2f %s : passage %d%s", stamp(), player.Name, number, if auto then " (auto, après une pause)" else " (repère de départ)"))
	return pass
end

local function passOf(player: Player): Pass
	local pass = passes[player]
	if pass == nil then
		pass = newPass(0, false)
		passes[player] = pass
		pcall(function()
			player:SetAttribute(Course.PassAttribute, 0)
		end)
	end
	return pass
end

local function start()
	startAt = Workspace:GetServerTimeNow()
	table.clear(passes)
	table.clear(stored)
	storedCount = 0
	markers = nil
	markersAt = -math.huge
	Workspace:SetAttribute(Course.StartAttribute, startAt)
	local alert = Guards.Alert
	local match = (Guards :: any).ConeMatch
	local notice = (Guards :: any).Notice
	print(string.format(
		"[GuardNotice] 0.00 début du relevé : portée %s, demi-angle %s°, contrôle toutes les %s s ; GuardConeMatch %s (marge du corps %s, retard %s s + ping × %s) ; GuardNoticeTrot %s (trot %s studs/s)",
		tostring(alert.Range),
		tostring(alert.ConeAngle),
		tostring(alert.ScanInterval),
		if GuardLightCone.Match() then "allumé" else "coupé",
		tostring(match and match.BodyMargin),
		tostring(match and match.LagBase),
		tostring(match and match.LagPingFactor),
		if notice ~= nil and LiveFeatures.On("GuardNoticeTrot") == true then "allumé" else "coupé",
		tostring(notice and notice.TrotSpeed)
	))
	if match ~= nil and LiveFeatures.On("GuardConeEdgeFix") == true then
		print(string.format("[GuardNotice] 0.00 GuardConeEdgeFix allumé : marge de portée %s stud(s) au bout du cône, seuil du magasin ouvert surveillé sur %s studs devant la vitrine",
			tostring(match.RangeMargin), tostring(match.ThresholdDepth)))
	end
	-- Cantin 07/12 (Features.GuardStateReadable) : états par joueur, son, parcours court, lignes LUMIÈRE.
	local readable = (Guards :: any).Readable
	if readable ~= nil and Readable ~= nil and LiveFeatures.On("GuardStateReadable") == true then
		print(string.format(
			"[GuardNotice] 0.00 GuardStateReadable allumé : états par joueur (>>> ÉTAT Seen, Searching, GaveUp, Chase ; « signe= » en fin de ligne), son de détection réarmé après %s s par vigile et par joueur, signal de bord %s ; parcours : repère 1 (départ) devant SALE, repère 2 (cachette) derrière BREAKFAST ; ligne LUMIÈRE toutes les %s s quand le joueur est dans le cône sans être vu",
			tostring(readable.SoundRearm), if LiveFeatures.On("SeenEdgeSignal") == true then "allumé" else "coupé (/feature SeenEdgeSignalDev on)", tostring(LIGHT_EVERY)))
	end
end

local function finish()
	for player, pass in passes do
		summary(player, pass)
		pcall(function()
			player:SetAttribute(Course.PassAttribute, nil)
		end)
	end
	table.clear(passes)
	print(string.format("[GuardNotice] %.2f fin du relevé", stamp()))
	Workspace:SetAttribute(Course.StartAttribute, nil)
end

local function refresh()
	local wanted = allowed and Workspace:GetAttribute(Course.Attribute) == true
	if wanted == on then
		return
	end
	on = wanted
	if wanted then
		start()
	else
		finish()
	end
end

-- workspace:SetAttribute("GuardNoticeDump", N) : les lignes gardées du passage N sont réécrites d'un bloc à la fin de la
-- sortie (relevé allumé ou coupé ; nil puis N pour recommencer). Le client fait de même (GuardNoticeCourseController).
local function dump()
	local wanted = Workspace:GetAttribute(Course.DumpAttribute)
	if type(wanted) ~= "number" then
		return
	end
	local list: { string } = stored[wanted] or {}
	print(string.format("[GuardNotice] --- relecture du passage %d : %d ligne(s) ---", wanted, #list))
	for _, text in list do
		print(text)
	end
	print(string.format("[GuardNotice] --- fin de la relecture du passage %d ---", wanted))
end

if allowed then
	local ok = pcall(function()
		Workspace:GetAttributeChangedSignal(Course.Attribute):Connect(refresh)
		Workspace:GetAttributeChangedSignal(Course.DumpAttribute):Connect(dump)
	end)
	if ok then
		refresh()
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		passes[player] = nil
	end)
end

function NoticeLog.On(): boolean
	return on
end

-- Repères de départ de la Supérette (cherchés au plus une fois toutes les 5 s tant qu'ils manquent).
local function startMarkers(now: number): { any }?
	if markers == nil and now - markersAt >= 5 then
		markersAt = now
		local store = Course.FindStore()
		markers = if store then Course.Markers(store) else nil
	end
	return markers
end

local function point(v: Vector3): string
	return string.format("(%.1f,%.1f)", v.X, v.Z)
end

-- Passage du joueur : repère de départ sous ses pieds, ou pause après un passage.
local function passFor(player: Player, position: Vector3, now: number): Pass
	local pass = passOf(player)
	local list = startMarkers(now)
	local under: number? = if list then Course.StartAt(list, position, START_RADIUS) else nil
	if under ~= pass.onStart then
		pass.onStart = under
		if under ~= nil and (under ~= pass.number or pass.auto or pass.active) then
			pass = setPass(player, under, false)
			pass.onStart = under
		end
	end
	return pass
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

function NoticeLog.Controls(model: any, label: string, eye: Vector3, look: Vector3, threeD: boolean, now: number, info: any)
	if not on then
		return
	end
	local alert = Guards.Alert
	local mine = prevs[model]
	if mine == nil then
		mine = setmetatable({}, { __mode = "k" }) :: any
		prevs[model] = mine
	end
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root == nil then
			mine[player] = nil
			continue
		end
		local position = root.Position
		local prev = mine[player]
		local res: any = info.tested[player]
		local reason: string? = info.skip[player]
		-- Le cône testé par le serveur (pose affichée et marge du corps avec GuardConeMatch), sinon la pose du serveur.
		local usedEye: Vector3 = if res and res.eye then res.eye else eye
		local usedLook: Vector3 = if res and res.look then res.look else look
		local inCone: boolean, edge: number, distance: number
		if res and res.edge ~= nil then
			inCone, edge, distance = res.inCone, res.edge, res.distance
		else
			inCone, edge, distance = GuardLightCone.Touch(usedLook, position - usedEye, threeD, 0)
		end
		mine[player] = { position = position, at = now, inCone = inCone }
		local pass = passFor(player, position, now) -- repère de départ : même loin du vigile
		if distance > alert.Range + EXTRA then
			continue
		end
		-- Hors du magasin (pas contrôlé) : une ligne seulement s'il est vraiment éclairé (dans le cône, un rayon libre).
		local outside = reason == "hors magasin"
		local outsideLit = outside and inCone and info.sees(player, usedEye, position) == true
		if outside and not outsideLit then
			continue
		end
		-- Passage tombé entre deux contrôles : le trajet coupe le cône, aucun des deux points n'y est.
		local between = false
		if res and res.from ~= nil then
			between = res.sweptIn == true and prev ~= nil and not prev.inCone
		elseif prev ~= nil and now - prev.at <= MAX_DT and not inCone and not prev.inCone then
			local travel = (position - prev.position).Magnitude
			-- Une téléportation (trajet plus long que sa marche ne le permet) n'est pas un passage.
			local character = player.Character
			local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
			local match = (Guards :: any).ConeMatch
			local reach = if humanoid and match then humanoid.WalkSpeed * match.TravelFactor * (now - prev.at) + match.TravelSlack else math.huge
			for i = 1, if travel > reach then 0 else math.min(math.ceil(travel / STEP) - 1, 40) do
				local p = prev.position:Lerp(position, i * STEP / travel)
				if GuardLightCone.Touch(usedLook, p - usedEye, threeD, 0) then
					between = true
					break
				end
			end
		end
		if pass.active and not inCone and not between and now - pass.lastConeAt > PAUSE then
			pass = setPass(player, pass.number + 1, true)
		end
		local seen = res ~= nil and res.seen == true
		local swept = res ~= nil and res.swept == true
		local detail = ""
		local shaded = false -- dans le cône, pas vu (un meuble arrête les trois rayons) : ligne LUMIÈRE (Cantin 07/12)
		if reason ~= nil then
			detail = `[pas contrôlé : {reason}]`
		elseif inCone and not seen then
			local blocked: string = info.blockers(player, usedEye, position)
			detail = `[{blocked}]`
			pass.hidden += 1
			shaded = true
			local named: { [string]: boolean } = {}
			for name in string.gmatch(blocked, ">([^;]+)") do
				if name ~= "libre" and not named[name] then
					named[name] = true -- une fois par contrôle et par objet
					pass.blockers[name] = (pass.blockers[name] or 0) + 1
				end
			end
		end
		-- Cône dessiné, estimé : pose affichée, sans marge du corps, un rayon libre.
		local dt = if prev then math.clamp(now - prev.at, 0, MAX_DT) else 0
		local drawnIn = GuardLightCone.Touch(usedLook, position - usedEye, threeD, 0)
		if drawnIn and (seen or outsideLit or (reason ~= nil and not outside and info.sees(player, usedEye, position) == true)) then
			pass.drawn += dt
		end
		pass.controls += 1
		if inCone or between then
			pass.active = true
			pass.lastConeAt = now
		end
		if outside then
			pass.outside += 1
		elseif inCone then
			pass.inCone += 1
		end
		if seen then
			pass.seen += 1
		end
		if between then
			pass.between += 1
			if swept then
				pass.caught += 1
			end
		end
		-- Cantin 07/12 (Features.GuardConeEdgeFix) : compté sur le seuil du magasin ; dans le cône grâce à la marge de portée.
		local sill = res ~= nil and res.sill == true
		local reach = res ~= nil and res.reach == true
		if sill then
			pass.sill += 1
		end
		if reach then
			pass.reach += 1
		end
		-- Cantin 07/12 (Features.GuardStateReadable) : l'état posé pour ce joueur (Guard/Readable), en fin de ligne.
		local readableOn = Readable ~= nil and Readable.On() == true
		local signed = if readableOn then " signe=" .. (Readable.SignOf(model, player) or "-") else ""
		say(pass.number, string.format(
			"[GuardNotice] %.2f P%d %s %s d=%.1f bord=%+.1f° cône=%s vu=%s%s de=%s à=%s entre2=%s jauge=%.2f état=%s%s%s%s",
			stamp(),
			pass.number,
			player.Name,
			label,
			distance,
			edge,
			if inCone then "oui" else "non",
			if seen then (if swept then "oui(balayage)" else "oui") else "non",
			detail,
			if prev then point(prev.position) else "-",
			point(position),
			if between then "oui" else "non",
			info.fill(player),
			info.state(player),
			if sill then " [seuil]" else "",
			if reach then " [marge de portée]" else "",
			signed
		))
		-- Cantin 07/12 (« derrière BREAKFAST, vérifie ce qui coupe la vue et d'où vient la lumière qui reste visible au sol ») :
		-- dans le cône sans être vu : d'où peut venir la lumière à sa place (Guard/LightDiag), LIGHT_EVERY s au plus.
		if shaded and readableOn and LightDiag ~= nil then
			local times = lightAt[model]
			if times == nil then
				times = setmetatable({}, { __mode = "k" }) :: any
				lightAt[model] = times
			end
			local last = times[player]
			if last == nil or now - last >= LIGHT_EVERY then
				times[player] = now
				local ok, text, feetLit, patch = pcall(LightDiag.Describe, model, usedEye, usedLook, threeD, player, position)
				if ok then
					pass.lights += 1
					if feetLit == true then
						pass.lightFeet += 1
					end
					if patch == true then
						pass.lightPatch += 1
					end
					say(pass.number, string.format("[GuardNotice] %.2f P%d %s %s LUMIÈRE (dans le cône, pas vu) : %s", stamp(), pass.number, player.Name, label, tostring(text)))
				else
					say(pass.number, string.format("[GuardNotice] %.2f P%d %s %s LUMIÈRE : relevé impossible (%s)", stamp(), pass.number, player.Name, label, tostring(text)))
				end
			end
		end
	end
end

function NoticeLog.Quiet(model: any, label: string, eye: Vector3, look: Vector3, threeD: boolean, now: number, state: string)
	if not on then
		return
	end
	local alert = Guards.Alert
	if now < (quietAt[model] or 0) then
		return
	end
	quietAt[model] = now + alert.ScanInterval
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root == nil then
			continue
		end
		local position = root.Position
		local inCone, edge, distance = GuardLightCone.Touch(look, position - eye, threeD, 0)
		if distance > alert.Range + EXTRA then
			continue
		end
		local pass = passFor(player, position, now)
		say(pass.number, string.format("[GuardNotice] %.2f P%d %s %s d=%.1f bord=%+.1f° cône=%s vu=-[hors ronde : pas de contrôle] à=%s état=%s",
			stamp(), pass.number, player.Name, label, distance, edge, if inCone then "oui" else "non", point(position), state))
	end
end

function NoticeLog.Event(player: Player, label: string, text: string)
	if not on then
		return
	end
	local pass = passOf(player)
	for _, key in { "REPÉRÉ", "TROT", "PERDU DE VUE", "INSPECTION", "« ! »" } do
		if string.find(text, key, 1, true) then
			pass.events[key] = (pass.events[key] or 0) + 1
		end
	end
	say(pass.number, string.format("[GuardNotice] %.2f P%d %s %s >>> %s", stamp(), pass.number, player.Name, label, text))
end

-- Cantin 07/12 (Features.GuardStateReadable ; Guard/Readable) : l'état posé pour ce joueur change (« - » : retiré).
function NoticeLog.State(player: Player, label: string, sign: string, detail: string)
	if not on then
		return
	end
	local pass = passOf(player)
	pass.states[sign] = (pass.states[sign] or 0) + 1
	say(pass.number, string.format("[GuardNotice] %.2f P%d %s %s >>> ÉTAT %s : %s", stamp(), pass.number, player.Name, label, sign, detail))
end

-- Cantin 07/12 : son de détection joué (true) ou retenu par le réarmement (false), compté dans le résumé du passage.
function NoticeLog.Cue(player: Player, played: boolean)
	if not on then
		return
	end
	local pass = passOf(player)
	if played then
		pass.cues += 1
	else
		pass.rearms += 1
	end
end

return NoticeLog

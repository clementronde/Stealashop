-- Banc tutosaut, commun (voir run.sh). CHUNK_S, CHUNK_M, CHUNK_C : trois mises en place existantes, chacune dans son environnement.
--   S (dixminutes, a28)       vrai TutorialService et le joueur automatique qui ne connaît que la consigne ;
--   M (l825 : a65 et a115)    vrais TrainingService, TrainingController et Shared/TrainingZone : le tapis, place et tailles du jeu ;
--   C (tutocourt2212, dixminutes) vrais TutorialV4Controller et TreadmillGoalController : l'écran.
-- Le joueur du banc n'appelle jamais setState("Jumping") : s'il descend du tapis, c'est en avançant.
checks, fails = 0, 0
function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
function charge(source, name)
	local env = setmetatable({}, { __index = getfenv(0) })
	local fn = assert(loadstring(source, "=" .. name))
	setfenv(fn, env)
	fn()
	return env
end

-- Le tapis de base dans une boutique du DEV (relevé dans Studio le 24/12, repère du UsePoint, −Z devant) : bande 5,16 × 6,32,
-- UseZone 12,78 × 8 × 13,11 en (0 ; 3,136 ; −1,077). Le UsePoint est ici en (0 ; 1,2 ; 0), debout en y = 4,2.
function nouveauTapis()
	local M = charge(CHUNK_M, "tapis")
	M.FLAGS = { TreadmillZoneEnter = true, TreadmillLock = true }
	local vec = M.Vector3.new
	local alice = M.newPlayer("Alice")
	local plot = M.newInst("Model", "PLOT_Shop_01", nil)
	plot._tags.PlayerPlot = true
	plot:SetAttribute("OwnerUserId", alice.UserId)
	plot.Parent = M.workspace
	table.insert(M.PLOTS, plot)
	M.OWNER[plot] = alice
	local model = M.buildTreadmill(plot, vec(0, 0, 0), { useZone = { size = vec(12.78, 8, 13.11), offset = vec(0, 4.336, -1.077) } })
	model:FindFirstChild("Belt").Size = vec(5.16, 0.2, 6.32)
	M.TrainingService.Init()
	M.startClient(alice)
	local hum = M.humOf(alice)
	local T = { M = M, vec = vec, alice = alice, hum = hum, sorties = {}, montees = 0, bond = 0 }
	function T.sur() return M.machineOf(alice) == "Treadmill" end
	function T.pos() return M.rootPos(alice) end
	function T.leave() M.LEAVE:Fire(alice) end -- la demande du client, reçue par le serveur
	-- Une image : `ou` (repère du tapis) si le joueur marche tout seul, sinon la direction tenue (dx, dz : 0, 0 = rien).
	function T.image(ou, dx, dz)
		local avant, etait = T.pos(), T.sur()
		M.setMove(alice, dx, dz)
		if not etait then
			if ou then
				M.moveTo(alice, ou)
			elseif dx ~= 0 or dz ~= 0 then -- marche à sa vraie vitesse (0 tant que le serveur le tient)
				M.moveTo(alice, vec(avant.X + dx * hum.WalkSpeed / 60, 3, avant.Z + dz * hum.WalkSpeed / 60))
			end
		end
		M.step(1 / 60, 1 / 60)
		local apres = T.pos()
		if T.sur() and not etait then
			T.montees += 1
		elseif etait then -- tenu, ou descendu à cette image : il n'a pas bougé d'un cheveu
			local d = vec(apres.X - avant.X, 0, apres.Z - avant.Z).Magnitude
			T.bond = math.max(T.bond, d)
		end
	end
	return T
end

-- L'écran, branché sur un tapis : la demande TrainLeave du vrai contrôleur va au vrai TrainingService.
function nouvelEcran(entree)
	local C = charge(CHUNK_C, "ecran")
	local E = { C = C, vec = C.Vector3.new, textes = {}, demandes = 0, tapis = nil }
	C.TRAIN_LEAVE = function()
		E.demandes += 1
		if E.tapis then E.tapis.leave() end
	end
	local t = C.OUVRIR(entree)
	E.t = t
	E.hum = t.root.Parent:FindFirstChildOfClass("Humanoid")
	E.attributs = t.player.Attributes
	-- 0,1 s d'écran ; note chaque texte montré (consigne, petite ligne, panneau de vitesse).
	function E.play(dx, dz)
		E.hum.MoveDirection = E.vec(dx, 0, dz)
		E.attributs.TrainingMachine = if E.tapis and E.tapis.sur() then "Treadmill" else nil
		t.play(0.1)
		local texte = C.NET(t.now())
		if texte ~= "" and E.textes[#E.textes] ~= texte then table.insert(E.textes, texte) end
		for _, autre in { t.sub() or "", t.board() or "" } do
			if string.find(autre, "JUMP", 1, true) or string.find(autre, "jump", 1, true) then E.saut = autre end
		end
		if string.find(string.upper(texte), "JUMP", 1, true) then E.saut = texte end
		return texte
	end
	function E.cle() return t.controller.GetState().Key end
	return E
end

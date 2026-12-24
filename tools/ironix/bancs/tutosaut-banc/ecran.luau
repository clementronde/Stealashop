-- Fin du morceau C (après tutocourt2212 et dixminutes/ecran.luau) : réseau, Humanoid, SubLabel, ce que le banc appelle.
do
	local base = world
	world = function(gameId, player, stubs, services)
		stubs["shared/Net/Net"] = { Client = { TrainLeave = { Fire = function() TRAIN_LEAVE() end } } }
		return base(gameId, player, stubs, services)
	end
end
local GAME1 = game1
OUVRIR = function(entree)
	game1 = function() return GAME1({ input = entree, sub = true }) end
	local t = ecran()
	t.root.Parent:Add(new("Humanoid", "Humanoid", { MoveDirection = vec(0, 0, 0) }))
	return t
end
POSE = pose
NET = net

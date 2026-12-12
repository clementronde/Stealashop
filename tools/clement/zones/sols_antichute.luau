-- sols_antichute.luau — 12/12, demande de Clément : « revoir les murs invisibles, on peut encore tomber ».
-- Les 20 murs de Map/LimitesInvisibles ferment bien le contour, mais un scan par rayons verticaux
-- (RespectCanCollide) a trouvé 3 trous dans le sol, à l'intérieur du contour :
--   A : sud du hub, x 10..61, z -290..-273 (bande entre le sol et la façade sud) ;
--   B : sud du hub, x 180..209, z -281..-273 ;
--   C : zone 3 (Noël), à l'est de la patinoire, x 716..724, z -149..-120.
-- Ce script pose une plaque invisible et collisionnable sous chacun (dessus à y = -0,1, juste sous le sol),
-- dans Map/LimitesInvisibles. Rejouable : les anciennes plaques Sol_AntiChute_* sont remplacées.
-- À lancer en Edit dans le DEV, DRY_RUN d'abord.

local DRY_RUN = true

assert(game.PlaceId == 131580149465482, "DEV seulement")
local lim = workspace:WaitForChild("Map"):WaitForChild("LimitesInvisibles")

local MARGE = 2
local TROUS = {
	{ "Sol_AntiChute_A_HubSud", 10, 61, -290, -273 },
	{ "Sol_AntiChute_B_HubSud", 180, 209, -281, -273 },
	{ "Sol_AntiChute_C_Z3Patinoire", 716, 724, -149, -120 },
}
local EPAISSEUR = 2
local DESSUS_Y = -0.1

local log = {}
for _, t in TROUS do
	local name, x1, x2, z1, z2 = t[1], t[2] - MARGE, t[3] + MARGE, t[4] - MARGE, t[5] + MARGE
	local size = Vector3.new(x2 - x1, EPAISSEUR, z2 - z1)
	local pos = Vector3.new((x1 + x2) / 2, DESSUS_Y - EPAISSEUR / 2, (z1 + z2) / 2)
	table.insert(log, string.format("%s pos(%.1f, %.1f, %.1f) taille %s", name, pos.X, pos.Y, pos.Z, tostring(size)))
	if not DRY_RUN then
		local old = lim:FindFirstChild(name)
		if old then old:Destroy() end
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = true
		p.CanTouch = false
		p.CastShadow = false
		p.Transparency = 1
		p.Material = Enum.Material.SmoothPlastic
		p.Size = size
		p.Position = pos
		p.Parent = lim
	end
end
print((DRY_RUN and "[DRY_RUN] " or "") .. table.concat(log, "\n"))
return (DRY_RUN and "[DRY_RUN] " or "") .. table.concat(log, "\n")

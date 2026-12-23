---------------------------------------------------------------- banc effetsarmes : avant l'arbre des modules
do
	local function patch(key, from, to)
		local src = assert(SOURCES[key], "source absente : " .. key)
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		assert(string.find(src, from, b + 1, true) == nil, "texte en double dans " .. key .. " : " .. from)
		SOURCES[key] = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
	end
	local FX, SHATTER = "client/Controllers/WeaponFx/WeaponHitFx.luau", "client/Controllers/ShatterController.luau"
	if EA_MODE == "coupe" then
		patch("shared/Config/Features.luau", "\tWeaponHitFx = true,\n", "\tWeaponHitFx = false,\n")
		patch("shared/Config/Features.luau", "\tWeaponHitFxDev = true,\n", "\tWeaponHitFxDev = false,\n")
	elseif EA_MODE == "absent" then
		SOURCES[FX] = nil
	elseif EA_MODE == "mut_double" then -- l'écho de son propre coup rejoue l'effet
		patch(SHATTER, "\tif hitter == player then\n\t\t-- son propre coup", "\tif hitter == player then\n\t\tplayHitFx(windowId, point, player, weaponHitFx.Held(player))\n\t\t-- son propre coup")
	elseif EA_MODE == "mut_arme" then
		patch(FX, "if hitter == player and (held == nil or held ~= WeaponHitFx.Held(player)) then", "if false then")
	elseif EA_MODE == "mut_rapide" then
		patch(FX, "local FULL_EVERY = 0.35", "local FULL_EVERY = 0")
	elseif EA_MODE == "mut_gouttes" then
		patch(SHATTER, "\tweaponFx(\"Swing\", false)", "\t")
	elseif EA_MODE == "mut_casse" then
		patch(SHATTER, "\tweaponFx(\"Break\", windowId) -- 23/12", "\t-- 23/12")
	elseif EA_MODE == "mut_fuite" then -- la copie n'est plus retirée quand l'arme quitte la main
		patch(FX, "tool.Parent ~= character then", "false then")
	elseif EA_MODE == "mut_autres" then
		patch(FX, "local few = low or hitter ~= player or", "local few = low or")
	elseif EA_MODE == "mut_contact" then
		patch(FX, "if (contact - origin).Magnitude > CONTACT_REACH then", "if false then")
	elseif EA_MODE == "mut_commun" then -- paillettes et nuage gardés avec l'effet propre
		patch(SHATTER, "\tif not own then", "\tif true then")
	elseif EA_MODE == "mut_rien" then -- effet propre annoncé même sans particule
		patch(FX, "\treturn played", "\treturn true")
	else
		assert(EA_MODE == "allume", "mode inconnu : " .. tostring(EA_MODE))
	end
	-- Refus prévu par le client (Shared/RefusedHit) : piloté par le banc ; vraie règle : banc refusedhit.
	SOURCES["shared/RefusedHit.luau"] = "return { on = function() return true end, windowRefused = function() return REFUSE.Reason end, setMuted = function() end }"
end
REFUSE = {}
PRELOADED = {}
-- Faux Roblox complété : ce que l'effet utilise et que le banc a16 n'avait pas.
EVENTS.Died = true
CFrame.lookAt = function(at, target)
	local z = (at - target).Unit
	local x = Vector3.new(0, 1, 0):Cross(z).Unit
	return CFrame.fromMatrix(at, x, z:Cross(x), z)
end
FX_LOG = {} -- { t, name, count, at, enabled }
local emitBase = Methods.Emit
Methods.Emit = function(self, count)
	assert(not rawget(self, "_destroyed"), "Emit sur un émetteur détruit")
	local holder = rawget(self, "_parent")
	local weapon = false
	local up = holder
	while up do
		if string.sub(up.Name, 1, 7) == "FX_Hit_" then
			weapon = true
		end
		up = rawget(up, "_parent")
	end
	if weapon then
		table.insert(FX_LOG, { t = now(), name = self.Name, count = count, at = if holder:IsA("Attachment") then holder.WorldPosition else holder.Position })
	else
		emitBase(self, count)
	end
end
CLEAR_LOG = {}
Methods.Clear = function(self)
	table.insert(CLEAR_LOG, { t = now(), name = self.Name })
end
for _, g in games do
	local base = g.GetService
	g.GetService = function(self, name)
		if name == "ContentProvider" then
			return { PreloadAsync = function(_, list)
				for _, image in list do
					table.insert(PRELOADED, image.Name)
				end
			end }
		end
		return base(self, name)
	end
end

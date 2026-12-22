--!nocheck
-- Banc l800 (12/12, L-800 : défense de la boutique). SCENARIO (posé par run.sh) : « on » (ShopAttackerMark,
-- ShopDefenseFling et LockBrokenDoor allumés, ShopDefenseMark coupé) ou « off » (les trois coupés). Voir run.sh.
-- Régressions attrapées : marque absente ou de 30 s au lieu de 20 ; interdiction passée à 30 s par la seule marque ; coup
-- loin de la porte refusé allumé ou permis coupé ; projection absente, vers la boutique, trop faible, ou faite coupé ;
-- verrou refusé porte cassée allumé, ou accepté coupé ; porte restée cassée sous le verrou ; intrus resté dedans.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("ShopLock", true)
setFeature("ShopDefenseMark", false)
setFeature("ShopDefenseMarkDev", false)
for _, name in { "ShopAttackerMark", "ShopDefenseFling", "LockBrokenDoor" } do
	setFeature(name, ON)
	setFeature(name .. "Dev", false)
end

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(CONTROLLERS, "ShopMarkController", "client/Controllers/ShopMarkController.luau")

startServer()
local PvP = sharedModule("Config/PvP")
local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
local cy = join("Cy", newProfile())
local dan = join("Dan", newProfile())
for _, p in { ada, bob, cy, dan } do
	giveBat(p)
end
advance(1.2)
startClient(ada)
local hits = {}
BatService.OnHit(function(hitter, target, usage)
	table.insert(hits, { hitter = hitter, target = target, usage = usage })
end)
local plot = shopOf(ada)
local S = refsOfShop(plot)
local id = windowIdOf(plot)
local MARK = "ShopMark_" .. plot:GetAttribute("PlotIndex")
local bounds = plot:FindFirstChild("Bounds")
local FAR = S.outside + S.front * 25

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function hitDoor(p, n)
	moveTo(p, S.outside + S.front * -3, S.front * -1)
	local tool = giveTool(p)
	for _ = 1, n do
		fireAs(p, "HitWindow", id)
		advance(0.2, 0.2)
	end
	tool:Destroy()
end
local function adaSwings(p)
	local pos = rootOf(p).Position
	moveTo(ada, pos + S.front * 3, -S.front)
	if not holdsBat(ada) then
		humanoidOf(ada):EquipTool(batOf(ada))
	end
	local count = #hits
	fireAs(ada, "SwingBat")
	flush()
	return #hits > count and hits[#hits].target == p, hits[#hits]
end
local function insideShop(p)
	local o = bounds.CFrame:PointToObjectSpace(rootOf(p).Position)
	local h = bounds.Size / 2
	return math.abs(o.X) <= h.X and math.abs(o.Y) <= h.Y and math.abs(o.Z) <= h.Z
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
-- Lancer relevé juste après le coup : vitesse de la racine, direction à plat par rapport au centre de la parcelle.
local function launchOf(p)
	local root = rootOf(p)
	local v = root.AssemblyLinearVelocity
	local away = flat(root.Position - bounds.Position)
	local dot = if flat(v).Magnitude > 1e-3 and away.Magnitude > 1e-3 then flat(v).Unit:Dot(away.Unit) else 0
	return flat(v).Magnitude, v.Y, dot
end
local function lastNote(player)
	local l = notifies(player)
	return if #l > 0 then l[#l].args[1] else nil
end
local function markHighlight(p)
	local character = p.Character
	return if character then character:FindFirstChild("ShopMarkHighlight") else nil
end

section(`valeurs (passe {SCENARIO})`)
check(PvP.AttackerMarkDuration == 10 and PvP.DefenseFling.Distance == 60 and PvP.DefenseFling.AirTime == 0.6, "Config/PvP : marque 10 s, projection 60 studs en 0,6 s (V0)")
check(PvP.KickRobCooldown == 60, "interdiction de 60 s (ShopDefenseMark coupé)")

section("un coup sur la porte marque Bob")
hitDoor(bob, 1)
local endsAt = bob:GetAttribute(MARK)
if ON then
	check(type(endsAt) == "number" and endsAt > serverNow() + 8 and endsAt <= serverNow() + 10, `marque de 10 s (fin dans {type(endsAt) == "number" and string.format("%.1f", endsAt - serverNow()) or "?"} s)`)
	check(cy:GetAttribute(MARK) == nil, "Cy pas marquée")
	advance(0.5)
	check(markHighlight(bob) ~= nil, "contour rouge sur Bob chez Ada (ShopMarkController)")
else
	check(endsAt == nil, "coupé : aucune marque")
end

section("Ada frappe Bob loin de la porte")
moveTo(bob, FAR, S.front * -1)
advance(PvP.BreakerMemory + 0.5)
local hitBob, last = adaSwings(bob)
if ON then
	check(hitBob and last.usage == "Intruder", `coup d'Ada sur Bob marqué, usage « Intruder » (trouvé {last and last.usage})`)
	advance(0.05)
	local left = PvPService.GetRobCooldown(bob, plot)
	check(left > 58 and left <= 60, `interdiction de 60 s gardée (reste {string.format("%.1f", left)})`)
	check(BatService.IsRagdolled(bob), "Bob en ragdoll (projeté)")
	local speed, up, dot = launchOf(bob)
	check(speed > 80 and speed <= 100.5, `lancer à plat ≈ 60 / 0,6 = 100 studs/s (trouvé {string.format("%.1f", speed)})`)
	check(up > 50 and up <= 60, `montée ≈ 58,9 studs/s (trouvé {string.format("%.1f", up)})`)
	check(dot > 0.9, `vers l'extérieur de la parcelle (cos {string.format("%.2f", dot)})`)
	check(bob:GetAttribute(MARK) == nil, "marque retirée à l'interdiction")
	advance(3)
	check(not BatService.IsRagdolled(bob), "Bob relevé après Bat.RagdollTime")
else
	check(not hitBob, "coupé : Ada ne peut pas frapper Bob loin de la porte")
end

section("marque finie après 10 s")
advance(3.5)
hitDoor(dan, 2)
moveTo(dan, FAR + Vector3.new(12, 0, 0), S.front * -1)
advance(10.5)
check(dan:GetAttribute(MARK) == nil, "plus de marque sur Dan")
check(not adaSwings(dan), "Ada ne peut plus frapper Dan")

section("intrus frappé dans la boutique")
advance(3.5)
check(breakDoor(cy, plot, 300), "Cy casse la porte d'Ada")
moveTo(cy, S.center)
advance(0.3)
local hitCy = adaSwings(cy)
check(hitCy, "Ada frappe Cy dans sa boutique")
advance(0.05)
check(not insideShop(cy), "Cy sortie de la boutique")
check(BatService.IsRagdolled(cy) == ON, if ON then "Cy projetée" else "coupé : Cy pas projetée")
advance(3)

section("verrou porte cassée")
WindowService.GetPlotRegen = function()
	return 0
end
WindowService.Rebuild(id)
advance(0.3)
local eve = join("Eve", newProfile())
advance(0.5)
check(breakDoor(eve, plot, 300), "Eve casse la porte d'Ada")
moveTo(eve, S.center)
advance(0.3)
check(WindowService.IsBroken(id) and plot:GetAttribute("StealOpen") == true, "porte cassée, boutique ouverte au vol")
ada:SetAttribute("LockReadyAt", nil)
moveTo(ada, S.outside) -- LockShopServerRange (audit du 15/12, allumé partout le 17/12) : le verrou se pose devant sa porte
fireAs(ada, "LockShop")
flush()
advance(0.3)
local u = plot:GetAttribute("LockedUntil")
if ON then
	check(type(u) == "number" and u - serverNow() > 25, `verrou posé porte cassée (reste {u and u - serverNow()})`)
	check(not WindowService.IsBroken(id), "porte refaite")
	check(plot:GetAttribute("StealOpen") == nil, "fenêtre de vol fermée")
	check(not insideShop(eve), "Eve sortie de la boutique")
	check(lastNote(ada) == "Shop locked for 30s!", `Notify à Ada : « {lastNote(ada)} »`)
else
	check(u == nil, "coupé : pas de verrou")
	check(lastNote(ada) == "Your door is broken: you can't lock it now!", `coupé : refus (« {lastNote(ada)} »)`)
	check(WindowService.IsBroken(id), "coupé : porte toujours cassée")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("BatService.Fling", "WARN"), "projection sans erreur")
check(not logHas("ShopMarkController", "WARN"), "ShopMarkController sans erreur")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)

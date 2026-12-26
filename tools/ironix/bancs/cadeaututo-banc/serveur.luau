------------------------------------------------------------------------------ cadeaututo, partie serveur (voir run.sh)
-- Vrai TutorialService sur la mise en place d'a28 : joueurs qui reviennent en jeu, profil du tuto fini.
local GIFT = "Z3_Hoverboard"
CACHES.server[moduleScript(ServicesFolder, "PvPService", "fake/PvPService")] = { IsBeginnerProtected = function() return true end }
local placed = {}
FakeUnbox.PlaceLocked = function(player, uid)
	PROFILES[player].Items[uid].Spot = { X = 9, Y = 0, Z = 0 }
	table.insert(placed, uid)
	return true
end
local function heure() return Workspace:GetServerTimeNow() end
local plots = 0
local function revient(prepare)
	plots += 1
	local plot, P = makePlot(300 + plots, -120, 0)
	local data = newProfile()
	data.Tutorial = { Step = 10, Done = true, Gifts = { EndGiftPending = true } }
	prepare(data)
	local p = makePlayer("R" .. plots, 7000 + plots, P.spawn)
	PROFILES[p] = data
	assignPlot(p, plot)
	return p, data, plot
end
local function offerts(data)
	local n, uid = 0, nil
	for id, entry in data.Items do if entry.Id == GIFT then n += 1 uid = id end end
	return n, uid
end
local function lu(p)
	local text = p:GetAttribute("TutoGift")
	if text == nil then return nil end
	local uid, at, new = string.match(text, "^([^|]+)|([^|]+)|(.*)$")
	return { uid = uid, reste = tonumber(at) - heure(), new = new }
end
local function presque(a, b) return type(a) == "number" and math.abs(a - b) <= 0.6 end

print("== parti pendant le second vol : l'objet est donné au retour")
local a, da = revient(function() end)
local n, uid = offerts(da)
check(n == 1 and presque(da.Items[uid].UnlockAt - heure(), 180), `un Hoverboard, 180 s ({n})`)
local g = lu(a)
if not ON then
	check(g == nil, "coupé : aucun attribut")
	step(2.5) check(#placed == 0, "2,5 s : pas encore posé")
	step(1) check(#placed == 1, "posé à 3 s, comme avant")
	step(20) check(a:GetAttribute("TutoGift") == nil, "coupé : toujours aucun attribut")
	da.Display["1"] = uid
	step(1) check(a:GetAttribute("TutoGift") == nil, "exposé : rien")
else
	check(g and g.uid == uid and presque(g.reste, 180) and g.new == "New", `attribut : cet objet, 180 s, « New » ({a:GetAttribute("TutoGift")})`)
	step(8.4) check(#placed == 0, "8,4 s : l'écran le cache encore, pas posé")
	step(1.2) check(#placed == 1 and placed[1] == uid, "posé à 9 s")
	da.Items[uid].UnlockAt -= 100
	step(1) g = lu(a)
	check(g and presque(g.reste, 180 - 100 - 10.6), `Open Now avance l'heure ({g and g.reste})`)

	print("== il repart et revient : le même cadeau, déjà vu")
	leave(a)
	plots += 1
	local plot2, P2 = makePlot(300 + plots, -120, 0)
	local b = makePlayer("Retour", 7100, P2.spawn)
	PROFILES[b] = da
	assignPlot(b, plot2)
	step(1)
	g = lu(b)
	check(offerts(da) == 1, "jamais un second don")
	check(g and g.uid == uid and g.new == "" and g.reste < 70, `attribut sans « New » ({b:GetAttribute("TutoGift")})`)
	-- Déverrouillé, repris, exposé.
	da.Items[uid].UnlockAt = heure() - 1
	step(1)
	check(lu(b) and lu(b).reste <= 0, "déverrouillé, au sol : encore dit")
	local e = da.Items[uid]
	e.AntiTheft, e.UnlockAt, e.Spot = nil, nil, nil
	step(1)
	check(lu(b) and lu(b).reste <= 0, "repris, pas encore exposé : encore dit")
	da.Display["1"] = uid
	step(1)
	check(b:GetAttribute("TutoGift") == nil, "exposé : plus rien")
	da.Display["1"] = nil
	step(1)
	check(b:GetAttribute("TutoGift") == nil, "retiré du présentoir : ne revient pas")

	print("== Open Now, puis repris avant le contrôle suivant")
	local c, dc = revient(function() end)
	local _, uc = offerts(dc)
	step(1)
	e = dc.Items[uc]
	e.AntiTheft, e.UnlockAt, e.Spot = nil, nil, nil
	step(1)
	check(lu(c) and lu(c).reste <= 0, `son heure d'avant ne compte plus ({c:GetAttribute("TutoGift")})`)
	dc.Items[uc] = nil
	step(1)
	check(c:GetAttribute("TutoGift") == nil, "vendu : plus rien")

	print("== au coffre ; volé à un autre ; pas de cadeau")
	local d, dd = revient(function() end)
	local _, ud = offerts(dd)
	step(1) dd.Vault["1"] = ud step(1)
	check(d:GetAttribute("TutoGift") == nil, "au coffre : plus rien")
	local f = revient(function(data)
		data.Tutorial.Gifts = { EndGift = true }
		data.Items = { vole = { Id = GIFT, Source = "PvP", At = 1, Zone = 2, AntiTheft = true, UnlockAt = heure() + 100, Spot = { X = 1, Y = 0, Z = 0 } } }
	end)
	step(1)
	check(f:GetAttribute("TutoGift") == nil, "un Hoverboard volé à un joueur n'est pas son cadeau")
	local h, dh = revient(function(data) data.Tutorial.Gifts = { EndGift = true } end)
	step(1)
	check(h:GetAttribute("TutoGift") == nil and offerts(dh) == 0, "cadeau vendu à la partie d'avant : ni attribut, ni second don")
end
summary()

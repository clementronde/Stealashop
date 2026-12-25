posed(make, ASSETS, { "Guard_Snore" })
local SNORE = "Guard_Snore"
local function live(model)
	local n = 0
	for _, inst in (model or g).Head:GetChildren() do
		if inst.Name == SNORE and inst:IsA("Sound") then
			n += 1
		end
	end
	return n
end
local ONE = if ON then 1 else 0
post(g, "Walk")
advance(1)
ok(#heard(SNORE) == 0, "éveillé : rien")
post(g, "Sleep", 60)
advance(0.2)
ok(live() == ONE and #heard(SNORE) == ONE, `endormi : un ronflement sur sa tête (lu {live()})`)
advance(3)
ok(live() == ONE and #heard(SNORE) == ONE, "un seul à la fois")
if ON then
	local sound = heard(SNORE)[1].sound
	ok(sound.Looped == false, "copie pas en boucle : elle finit d'elle-même")
	sound.Ended:Fire("")
	advance(0.1)
	ok(live() == 1 and #heard(SNORE) == 2, "fini : rejoué tout de suite")
end
g:SetAttribute("GuardLifeUntil", Workspace:GetServerTimeNow() + 0.8)
advance(0.1)
ok(live() == 0, "réveil (GuardWake) : coupé net")
local before = #heard(SNORE)
post(g, "Walk")
advance(3)
ok(live() == 0 and #heard(SNORE) == before, "debout : plus rien")
post(g, "Sleep", 60)
advance(0.2)
ok(live() == ONE, "rendormi")
post(g, nil)
advance(0.1)
ok(live() == 0, "état retiré par le serveur (interrupteur du vigile, poursuite) : coupé net")
post(g, "Sleep", 60)
advance(1.2)
ok(live() == ONE, "rendormi")
moveTo(alice, Vector3.new(X + 300, 3, -30))
advance(0.5)
ok(live() == 0, "joueur loin : coupé")
moveTo(alice, Vector3.new(X, 3, -30))
advance(1.5)
ok(live() == ONE, "revenu près de lui : il ronfle")
local Moments = requireModule(ReplicatedStorage.Shared.MomentSounds, "client")
local isOn = Moments.On
Moments.On = function() return false end -- interrupteur coupé en cours de partie
advance(0.1)
ok(live() == 0, "interrupteur coupé pendant qu'il dort : coupé net")
Moments.On = isOn
advance(1.2)
ok(live() == ONE, "rallumé : il ronfle")
local last = heard(SNORE)
g.Parent = nil
advance(0.1)
ok(live() == 0 and (not ON or last[#last].sound.Parent == nil), "vigile disparu : son détruit")
before = #heard(SNORE)
advance(3)
ok(#heard(SNORE) == before, "rien ne repart sans lui")
ok(not logHas("GuardLifeController]", nil, "client"), "aucune erreur du contrôleur")
ok(not logHas(SNORE, "WARN"), "aucun avertissement pour un son absent")
fin()

--!nocheck
-- Banc rarete2212, partie « prise » (Cantin 22/12) : le payload de l'objet dit qui l'a pris sur le rayon (TakenBy). Vrais
-- StoreHeistService, CarryService, GuardService, BatService et vrais remotes (OpenShelfBox, GrabItem, GrabDropped), faux Roblox
-- d'a202 comme coteobjet. La partie « tests.luau » dit ce que le rangement en fait.
moduleScript(SERVICES, "DisplayService", "stub/DisplayServiceFull")
startAll(true)
local A = player("Alice", Vector3.new(60, 3, 10))
local B = player("Bob", Vector3.new(60, 3, 6))
flush()
check(A.UserId ~= B.UserId and type(A.UserId) == "number", "deux joueurs, deux UserId")
local function taker(p)
	local payload = Carry.GetPayload(p)
	return payload and payload.TakenBy, payload
end
local function pickUp(p, dropId)
	local _, position = Carry.GetDrop(dropId)
	moveTo(p, position + Vector3.new(0, 3, 2), Vector3.new(0, 0, -1))
	flush()
	fireAs(p, "GrabDropped", dropId, "Begin")
	advance(BatCfg.DroppedGrabTime + 0.05)
	fireAs(p, "GrabDropped", dropId, "End")
	flush()
	return Carry.IsCarrying(p)
end
local STREET = Vector3.new(60, 0, 4)

section("1 ouverture : l'objet part sur la tête de l'ouvreur")
reopen(A, STORE_A)
check(openAndCarry(A, STORE_A, 1) ~= nil, "la cinématique part")
local who, stolen = taker(A)
check(who == A.UserId, `le preneur est Alice (lu {who})`)

section("2 lâché, repris par elle, puis ramassé par Bob, puis passé de la main à la main")
moveTo(A, STREET + Vector3.new(0, 3, 0))
flush()
local drop = Carry.Drop(A, STREET)
flush()
check(drop ~= nil and not Carry.IsCarrying(A), "l'objet tombe dans le couloir")
check(drop ~= nil and pickUp(A, drop), "Alice le reprend (GrabDropped)")
who = taker(A)
check(who == A.UserId, `toujours pris par Alice (lu {who})`)
drop = Carry.Drop(A, STREET)
flush()
moveTo(A, Vector3.new(40, 3, 10))
check(drop ~= nil and pickUp(B, drop), "Bob le ramasse (GrabDropped)")
local whoB, payloadB = taker(B)
check(whoB == A.UserId and payloadB == stolen, `Bob porte un objet pris par Alice (lu {whoB})`)
check(Carry.Transfer(B, A, "Recovered") and taker(A) == A.UserId, "Transfer (dénonciation) vers Alice : pris par Alice")
check(Carry.Transfer(A, B, "Recovered") and taker(B) == A.UserId, "Transfer vers Bob : toujours pris par Alice")

section("3 revenu sur le rayon, pris par Bob : c'est lui le voleur")
Carry.Fail(B, "Died") -- l'objet revole vers son rayon
advance(4)
local back = itemAt(STORE_A, 1)
check(back ~= nil and back:GetAttribute("ItemId") == stolen.ItemId, "l'objet est de nouveau sur le rayon 1")
if STORE_A:GetAttribute("HeistOpen") ~= true then
	reopen(B, STORE_A)
end
check(takeItem(B, STORE_A, 1), "Bob le prend (GrabItem)")
local whoNew, payloadNew = taker(B)
check(whoNew == B.UserId and payloadNew ~= stolen, `le preneur est Bob (lu {whoNew})`)
check(stolen.TakenBy == A.UserId, "l'ancien payload n'a pas bougé")
Carry.Consume(B)
advance(1)

section("4 ouvert par Alice, resté sur le rayon, pris par Bob après la réservation")
if STORE_A:GetAttribute("HeistOpen") ~= true then
	reopen(A, STORE_A)
end
local start = Carry.StartCarry
Carry.StartCarry = function() return false end
check(openAndCarry(A, STORE_A, 2) ~= nil, "la cinématique part")
Carry.StartCarry = start
check(not Carry.IsCarrying(A) and itemAt(STORE_A, 2) ~= nil, "portage refusé : l'objet attend sur le rayon, réservé à Alice")
advance(SO.ReserveTime + 1)
if STORE_A:GetAttribute("HeistOpen") ~= true then
	reopen(B, STORE_A)
end
check(takeItem(B, STORE_A, 2) and taker(B) == B.UserId, `le preneur est Bob, pas l'ouvreuse (lu {(taker(B))})`)

section("5 rien au client")
local sent = 0
check(#REMOTE_LOG > 0, "des remotes ont été envoyés")
for _, e in REMOTE_LOG do
	for _, arg in e.args do
		if type(arg) == "table" and (rawget(arg, "TakenBy") ~= nil or rawget(arg, "Kind") == "NPCItem") then
			sent += 1
		end
	end
end
check(sent == 0, `aucun remote ne porte le payload (vu {sent})`)
summary("banc rarete2212 prise")

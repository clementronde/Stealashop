--!nocheck
-- Banc quetesplus, partie « trace » : le même scénario avec le code d'avant et le nouveau, coupé ; run.sh compare les sorties.
advance(1000)
forceFeatures()
startServer()
questTest("days 100")
addStores(1, 2)
addStores(2, 2)
local ada = join("Ada", profile(3, 2), 9001)
-- L'autre joueur n'a pas de profil : deux joueurs tirés à minuit le seraient dans un ordre variable d'un lancement à l'autre.
local bob = make("Player", { Name = "Bob", UserId = 9002 }, nil)
local function dump(label)
	for _, player in { ada } do
		local attributes = {}
		for name, value in player:GetAttributes() do
			if string.sub(name, 1, 5) == "Quest" then
				attributes[name] = value
			end
		end
		print(`TRACE {label} {player.Name} {dataOf(player).Cash} {literal(dataOf(player).Quests)} {literal(attributes)}`)
	end
end
advance(1.5)
for step = 1, 120 do
	for _, player in { ada } do
		local other = bob
		fireList(STOWED, player, `u{step}`, "Z1_Brocoli", "STORE_Z1_1")
		CarryService.Give(player, { Kind = "NPCItem", StoreId = "STORE_Z1_1", ItemId = "Z1_Brocoli" }); flush()
		fireList(HITS, player, "STORE_Z1_1", "NPC", STORES.STORE_Z1_1, 1)
		fireList(BROKEN, { Kind = "NPC", Breaker = player, WindowId = "STORE_Z1_1", Model = STORES.STORE_Z1_1 })
		fireList(PVP_ENDED, player, other, "Z1_Brocoli", if step % 2 == 0 then "Stolen" else "Returned", "x")
		fireList(BAT, player, other, "Free")
		fireList(CAUGHT, player, 1, false, true)
		DataService.AddCash(player, 1000 * step); flush()
		TRAINING[player] = step % 3 == 0
		claimQuest(player, step % 3 + 1)
	end
	dump(step)
	if step % 4 == 0 then
		questTest("days 1")
	end
end
for _, player in { ada } do
	for _, message in notifies(player) do
		print(`TRACE message {player.Name} {message.args[1]} {message.args[2]}`)
	end
	print(`TRACE télémétrie {player.Name} {#telemetryOf(player)} {#eventsOf(player)}`)
end
print("TRACE fin")

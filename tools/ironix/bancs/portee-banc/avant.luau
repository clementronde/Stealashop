local function pickPlace(current: Run): (number?, Vector3?)
	for _ = 1, #Zones do
		if #current.Zones == 0 then
			for zone = 1, #Zones do
				table.insert(current.Zones, random:NextInteger(1, #current.Zones + 1), zone)
			end
		end
		local zone = table.remove(current.Zones) :: number
		for _ = 1, SPOT_TRIES do
			local spot = ItemRainService.FindSpotIn({ Zone = zone, Taken = {}, Spacing = 0, Clearance = Config.CenterClearance })
			if spot ~= nil then
				return zone, spot
			end
		end
	end
	warnOnce("place", "aucun sol libre dans le couloir : vague annulée")
	return nil, nil
end
local function randomZone(): number?
	local list = TruckEvent.SpawnZones
	if #list == 0 then
		return nil
	end
	return list[random:NextInteger(1, #list)]
end

--!nocheck
-- Banc giftzone : deux codes « Item » de test ajoutés à la liste du serveur (server/Services/Code/GiftCodes.luau, vide
-- depuis a511) avant le chargement : GiftZone1 (colis Standard), GiftZone2 (colis Standard, MinZone 2).
do
	local key = "server/Services/Code/GiftCodes.luau"
	local s = SOURCES[key]
	assert(s, "GiftCodes.luau pas monté")
	local a, b = string.find(s, "local List: { Codes.GiftCode } = {", 1, true)
	assert(a, "liste des codes introuvable")
	SOURCES[key] = string.sub(s, 1, b)
		.. '\n{ Code = "GiftZone1", Reward = { Kind = "Item", Tier = "Standard" } },'
		.. '\n{ Code = "GiftZone2", Reward = { Kind = "Item", Tier = "Standard", MinZone = 2 } },'
		.. '\n{ Code = "GiftZone3", Reward = { Kind = "Item", Tier = "Standard" } },'
		.. string.sub(s, b + 1)
end

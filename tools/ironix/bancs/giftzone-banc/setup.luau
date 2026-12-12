--!nocheck
-- Banc giftzone : vrai CodeService et sa liste (après setup266, qui monte QuestService, WheelService et Prize/Grant).
moduleScript(SERVICES, "CodeService", "server/Services/CodeService.luau")
moduleScript(folder(SERVICES, "Code"), "GiftCodes", "server/Services/Code/GiftCodes.luau")
function redeem(player, text)
	local status = serverModule("CodeService").Redeem(player, text)
	flush()
	return status
end

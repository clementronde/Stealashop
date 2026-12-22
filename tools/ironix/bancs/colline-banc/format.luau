-- Roi de la colline (Cantin 21/12 ; HillService, Config/Hill) : le format n'existe qu'avec Features.HillEvent (ou HillEventDev
-- dans le jeu DEV), lu au chargement. Shared/LiveFeatures absent (bancs à liste de modules fixe) : coupé.
local HILL_EVENT: boolean = (function(): boolean
	local ok, on = pcall(function(): any
		return (require(script.Parent.Parent.LiveFeatures) :: any).On("HillEvent")
	end)
	return ok and on == true
end)()
if HILL_EVENT then
	table.insert(Formats, { Id = "HillKing", DisplayName = "KING OF THE HILL", Effect = "Stay alone at the flag the longest to win an item", Duration = 3 * 60, Effects = {} } :: Format)
end


--!strict
-- Friction (L-1048, 24/12) : un service vient de refuser quelque chose à un joueur ; il le dit ici, en une ligne, là où il refuse
-- déjà. server/Services/Telemetry/Friction le compte (événement Blocked). La règle du refus reste dans son service.
-- Sans effet sur le jeu : jamais d'erreur, jamais de yield ; personne à l'écoute (client, mesures coupées, banc) : rien.
--
-- Accroche, protégée pour un faux arbre de banc sans ce module :
--   pcall(function() (require(Shared.Friction) :: any).Blocked(player, "BagFull") end)
--
-- API
--   Friction.Blocked(player, reason, zone?)   reason : clé de Config/Telemetry.Friction.Reasons (une autre est ignorée) ; zone :
--                                             celle de l'endroit qui refuse, sinon celle où se trouve le joueur
--   Friction.Handler                          posé par Telemetry/Friction.Start

local Friction = {}

Friction.Handler = nil :: ((player: Player, reason: string, zone: number?) -> ())?

function Friction.Blocked(player: Player, reason: string, zone: number?)
	local handler = Friction.Handler
	if handler ~= nil then
		pcall(handler, player, reason, zone)
	end
end

return Friction

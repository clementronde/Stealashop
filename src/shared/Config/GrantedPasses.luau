--!strict
-- Gamepasses offerts par le studio (concours, récompenses), sans achat sur Roblox (Cantin, 20/12).
-- Lu par MonetizationService (checkPasses, hasPass) avec l'interrupteur Features.GrantedPasses : un joueur listé ici
-- possède ces gamepasses exactement comme s'il les avait achetés (bonus, titre, tag), à chaque arrivée. Rien n'est écrit
-- dans son profil : retirer sa ligne retire le cadeau au prochain serveur.
-- Clé = UserId Roblox (jamais le pseudo, qui peut changer) ; valeur = { [clé du gamepass, Config/Monetization] = true }.

local DeepFreeze = require(script.Parent.DeepFreeze)

local GrantedPasses: { [number]: { [string]: boolean } } = {
	[11058526269] = { VIP = true }, -- Thepogo17 : gagnante d'un concours (Cantin, 20/12)
}

return DeepFreeze(GrantedPasses)

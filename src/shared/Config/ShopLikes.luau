--!strict
-- Likes des boutiques (Clément 14/12, précisé par Cantin ; Features.ShopLikes / ShopLikesDev) : devant chaque boutique de
-- joueur, près du grand socle « BEST ITEM » (RarestDisplay, Config/Vfx), un autre joueur peut liker la BOUTIQUE (jamais
-- l'objet montré) ; le nombre de likes reçus s'affiche à côté du socle. Lu par ShopLikeService (serveur : règles,
-- sauvegarde, texte du compte) et ShopLikeController (client : invite). Valeurs V0 du chef code (14/12), absentes du doc.
--
-- Règles V0 : un like par joueur et par boutique (par propriétaire, UserId), pour toujours ; pas de like de sa propre
-- boutique ; pas d'annulation ; aucun gain ni récompense. Le serveur refuse un like donné de plus loin que MaxDistance
-- studs du point du like.
--
-- Noms proposés à Clément (Contract/Models, enfants facultatifs de RarestDisplay) :
--   LikePrompt : Attachment ou BasePart du socle où se pose l'invite « Like » ; absent : la pièce du socle elle-même
--     (PrimaryPart, sinon sa première BasePart) ;
--   LikeCount : TextLabel (dans un BillboardGui ou une SurfaceGui du socle) où le serveur écrit le nombre de likes
--     (Format.short : « 12 », « 1.2K ») ; absent : rien d'écrit, aucun visuel créé par le code.
-- Pour plus tard (Cantin 14/12, ne pas coder) : personnalisation du socle.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Vfx = require(script.Parent.Vfx)

local ShopLikes = {
	SocleName = Vfx.RarestDisplay.Model, -- « RarestDisplay » : grand socle BEST ITEM de PLOT_Shop (Clément)
	PromptPoint = "LikePrompt", -- Attachment ou BasePart dans le socle (facultatif)
	CountLabel = "LikeCount", -- TextLabel dans le socle (facultatif)
	-- Invite (côté client, créée par ShopLikeController ; jamais dans le modèle de Clément côté serveur).
	PromptName = "ShopLikePrompt",
	PromptAction = "Like",
	PromptObject = "Shop",
	PromptDistance = 10, -- studs (MaxActivationDistance)
	PromptHold = 0.3, -- s d'appui
	-- Serveur : distance au plus entre le personnage (HumanoidRootPart) et le point du like ; PromptDistance + marge du
	-- réseau (un personnage qui marche a pu bouger de quelques studs entre l'appui et l'arrivée de l'appel).
	MaxDistance = 16,
	-- Plafond de la mémoire des likes donnés (champ LikedShops du profil du joueur qui like) : au-delà, plus aucun like
	-- (jamais un oubli, qui permettrait un 2e like). ~18 octets par entrée : 5 000 entrées ≈ 90 Ko, sous 3 % des 4 Mo
	-- d'une clé de DataStore.
	MaxLiked = 5000,
	-- Messages (Notify), en anglais. %s = nom affiché de l'autre joueur.
	Messages = {
		Liked = "You liked %s's shop!",
		Received = "%s liked your shop!",
		Already = "You already liked this shop!",
		Own = "You can't like your own shop.",
		Full = "You can't like more shops.",
	},
}

-- Socle BEST ITEM de la parcelle `plot`, ou nil.
function ShopLikes.FindSocle(plot: Instance): Instance?
	return plot:FindFirstChild(ShopLikes.SocleName, true)
end

-- Point du like de la parcelle `plot` : LikePrompt du socle (Attachment ou BasePart), sinon la pièce du socle ; nil sans
-- socle (aucun like possible sur cette parcelle). Même règle pour le client (invite) et le serveur (distance).
function ShopLikes.Anchor(plot: Instance): Instance?
	local socle = ShopLikes.FindSocle(plot)
	if socle == nil then
		return nil
	end
	local point = socle:FindFirstChild(ShopLikes.PromptPoint, true)
	if point ~= nil and (point:IsA("Attachment") or point:IsA("BasePart")) then
		return point
	end
	if socle:IsA("BasePart") then
		return socle
	end
	if socle:IsA("Model") and socle.PrimaryPart ~= nil then
		return socle.PrimaryPart
	end
	return socle:FindFirstChildWhichIsA("BasePart", true)
end

-- Position dans le monde d'un point rendu par Anchor.
function ShopLikes.Position(anchor: Instance): Vector3?
	if anchor:IsA("Attachment") then
		return anchor.WorldPosition
	elseif anchor:IsA("BasePart") then
		return anchor.Position
	end
	return nil
end

return DeepFreeze(ShopLikes)

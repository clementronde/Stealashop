--!strict
-- InventoryFullAlert (L-842, demande de Clément du 12/12 ; Features.InventoryFullAlert / InventoryFullAlertDev) : le refus
-- « inventaire plein » se voit au moment où le joueur essaie de prendre ou de recevoir un objet.
--   Serveur : chaque service qui refuse déjà une prise pour inventaire plein (DisplayService.HasInventoryRoom) garde son
--   message et sa cadence, et passe seulement le genre de son Notify par KindFor : « InventoryFull » interrupteur allumé
--   (lu à chaque refus, LiveFeatures.On), sinon le genre d'avant (« Warning »). Aucune règle d'inventaire ne change.
--   Client : NotifyController reçoit le genre Kind et montre, à la place du message du bas, « INVENTORY FULL! » en rouge
--   au centre de l'écran avec « Display or sell an item » dessous, et joue Sound (FallbackSound s'il n'est pas dans
--   Assets/Sounds) : Controllers/UI/InventoryFullAlert. Un refus qui revient pendant que l'alerte est à l'écran la
--   prolonge sans la rejouer (ni son, ni rebond) : une seule alerte par tentative.
-- Shared/LiveFeatures absent ou en erreur (faux arbre d'un banc) : genre d'avant.
--
-- API :
--   InventoryFullAlert.On() -> boolean
--   InventoryFullAlert.KindFor(kind) -> string     Kind si allumé, sinon `kind` (le genre d'avant)

local Shared = script.Parent

local InventoryFullAlert = {}

-- Genre du Notify (Net/Definitions : Notify(message, kind?), kind de 32 caractères au plus).
InventoryFullAlert.Kind = "InventoryFull"
-- Textes et rendu (anglais, L-036 ; mots de Clément, L-842). Couleur : le rouge « fermer » de la planche 10.6 (E8413C),
-- celui de l'alerte de vol et du chrono de braquage. Rebond, durée à l'écran et effacement : ceux des messages du bas
-- (Config/UiMotion.Toast).
InventoryFullAlert.Title = "INVENTORY FULL!"
InventoryFullAlert.Subtitle = "Display or sell an item"
InventoryFullAlert.Color = Color3.fromHex("E8413C")
InventoryFullAlert.SubtitleColor = Color3.new(1, 1, 1)
InventoryFullAlert.Sound = "UI_Error_InventoryFull" -- SON-008, choisi par Clément à l'écoute
InventoryFullAlert.FallbackSound = "UI_Deny" -- le son de refus validé (Config/UiMotion.Sounds.Deny), en attendant

local live: any = nil
local looked = false

function InventoryFullAlert.On(): boolean
	if not looked then
		looked = true
		local module = Shared:FindFirstChild("LiveFeatures")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			live = if ok and type(result) == "table" then result else nil
		end
	end
	if live == nil then
		return false
	end
	local ok, on = pcall(live.On, "InventoryFullAlert")
	return ok and on == true
end

function InventoryFullAlert.KindFor(kind: string): string
	return if InventoryFullAlert.On() then InventoryFullAlert.Kind else kind
end

return InventoryFullAlert

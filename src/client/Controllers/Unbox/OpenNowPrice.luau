--!strict
-- L-467 partie 2 (Cantin, 15/12) : le prix Open Now du palier sur l'étiquette d'antivol (BB_AntiTheft.OpenNowPrice, TextLabel
-- facultatif de Clément). Le prix vient du palier que le serveur proposerait (Monetization.LockedSkipTier) : le client
-- n'invente rien. Élément absent : rien n'est créé. Interrupteur coupé : l'appelant n'appelle pas Apply, le label reste tel
-- que Clément l'a posé.

local OpenNowPrice = {}

local ROBUX_SIGN = "\u{23E3}" -- le ⏣ du jeu (SpeedBoostButton, « ONLY ⏣ 49 »)

-- « ⏣ 19 » pour un palier, nil sans palier.
function OpenNowPrice.Text(tier: { Price: number }?): string?
	if tier == nil or type(tier.Price) ~= "number" then
		return nil
	end
	return `{ROBUX_SIGN} {tier.Price}`
end

-- Montre le prix du palier chez le propriétaire pendant l'antivol (show et tier), le cache sinon. label nil : rien.
function OpenNowPrice.Apply(label: TextLabel?, show: boolean, tier: { Price: number }?)
	if label == nil then
		return
	end
	local text = if show then OpenNowPrice.Text(tier) else nil
	if text then
		if label.Text ~= text then
			label.Text = text
		end
		if not label.Visible then
			label.Visible = true
		end
	elseif label.Visible then
		label.Visible = false
	end
end

return OpenNowPrice

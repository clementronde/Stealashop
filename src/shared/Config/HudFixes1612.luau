--!strict
-- Petits retours de Clément du 16/12 sur le HUD (liaison L-929 point 2, L-935 points 10, 11, 15, 17 et 18 ; interrupteur
-- Features.HudFixes1612 / HudFixes1612Dev). Rien n'est inventé côté visuel : les styles, sons et images sont ceux déjà
-- validés (Config/LiveEvents, Config/UiMotion, Config/Bubbles, sons existants) ; les valeurs marquées V0 sont à confirmer.
local DeepFreeze = require(script.Parent.DeepFreeze)

local HudFixes1612 = {
	-- Point 2 : les bonus de BottomRow (Config/Hud.BottomRow : « +0% », ×2 Cash, ×2 Speed, VIP) deviennent des pastilles de
	-- EventPillsController (bas à droite, au-dessus du compteur, même style que les icônes d'événement), avec leur bulle au
	-- survol (nom, effet, temps restant pour le boost ×2 argent). Les pastilles de Clément dans UI_HUD sont alors cachées.
	-- Name : « %s » = le facteur (« ×2 »). Icon, Color, Sources : ceux des pastilles de boost déjà validées (LiveEvents.BoostPills) ;
	-- sans image, l'image de la pastille de Clément dans UI_HUD, sinon Glyph. Textes V0.
	Bonus = {
		Friend = { Name = "FRIEND BONUS", Line = "Extra cash with friends in your server", Color = "#4FD2FF", Glyph = "+%" },
		Vip = { Name = "VIP BONUS", Line = "Extra income for VIPs", Color = "#FFD23F", Glyph = "VIP" },
		Cash = { Name = "%s CASH", Line = "Multiplies your cash gains", Color = "#5CFF4A", Icon = "rbxassetid://70607106051026" },
		Training = { Name = "%s SPEED", Line = "Multiplies your treadmill gains", Color = "#FFD23F", Sources = { "UI_Icon_SpeedBoost" }, Glyph = "⚡" },
	},
	-- Point 10 : liseré des bulles payantes. Une UIStroke de la copie dont la couleur est jaune (teinte HueMin à HueMax sur 1,
	-- saturation au moins MinSaturation) est éteinte ; les contours noirs des textes restent.
	-- L-935 point 29 (Clément 16/12, redit par Cantin le 17/12 : « retirer contour rouge bulle payante ×10 speed ») : le
	-- contour extérieur RimOuter.RimOuterStroke du modèle (#8A4B00, teinte 0,09, qui paraît rouge sur la bulle violette)
	-- s'éteint aussi : HueMin 0,1 → 0,05. Contours noirs (saturation basse) toujours gardés.
	PaidBubble = { HueMin = 0.05, HueMax = 0.17, MinSaturation = 0.5 },
	-- Point 15 : « +$X » qui monte de la plaque (copie de BB_Gain, style Cash validé, UiMotion.CollectText), plus petit que
	-- celui du joueur : Scale = part de la taille de BB_Gain (V0). MaxAge : s au plus entre le contact (OnCollect) et la hausse
	-- de Cash pour que le gain vienne de cette plaque.
	PadPop = { Scale = 0.6, MaxAge = 3, Lifetime = 5 },
	-- Point 17 : tic des curseurs MUSIC et SOUND EFFECTS pendant le glissement. Son : celui de L-432 (Assets/Sounds/UI/
	-- UI_SliderTick, Volume de Clément gardé). Un tic par cran (1 / Notches de la course) ; PlaybackSpeed de MinSpeed (valeur au plus
	-- bas) à MaxSpeed (au plus haut), valeurs écrites dans L-432.
	SliderTick = { Sound = "UI_SliderTick", Notches = 20, MinSpeed = 0.9, MaxSpeed = 1.15 },
}

export type HudFixes1612 = typeof(HudFixes1612)

return DeepFreeze(HudFixes1612)

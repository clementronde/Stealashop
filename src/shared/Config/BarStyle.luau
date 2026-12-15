--!strict
-- BarStyle (L-853, Clément 13/12 : « toutes les barres du jeu au même style que la barre de PV », UI-022) : la recette de
-- la barre de PV validée par Clément, pour les barres que le CODE crée lui-même (Controllers/UI/BarStyle ; interrupteur
-- Features.BarsHpStyle / BarsHpStyleDev). Les barres posées par Clément (StarterGui, Assets/UI) prennent ce style par son
-- script tools/clement/ui022_barres_style_pv.luau ; ces valeurs en sont la copie exacte (aucune valeur inventée) :
-- coins droits (aucun UICorner), piste bleu nuit #10152E un peu transparente, bord sombre fin #05070F (jointure Miter),
-- remplissage lime en dégradé vertical (plus clair en haut, 6 points, cassure à 40 %) et reflet droit FillGloss (16 %
-- de la hauteur, #F3FFD0, 34 % à 0 % d'opacité).

local DeepFreeze = require(script.Parent.DeepFreeze)

local BarStyle = {
	TrackColor = Color3.fromHex("#10152E"),
	TrackTransparency = 0.06,
	StrokeColor = Color3.fromHex("#05070F"),
	ScreenStrokePx = 1.5, -- bord d'une barre d'écran (FixedSize)
	FillGradient = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#C6FF4F")),
		ColorSequenceKeypoint.new(0.12, Color3.fromHex("#B9FC42")),
		ColorSequenceKeypoint.new(0.39, Color3.fromHex("#A3F632")),
		ColorSequenceKeypoint.new(0.41, Color3.fromHex("#7DE81A")),
		ColorSequenceKeypoint.new(0.72, Color3.fromHex("#6AD715")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#55C410")),
	}),
	GlossName = "FillGloss",
	GlossColor = Color3.fromHex("#F3FFD0"),
	GlossHeight = 0.16,
	GlossTransparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.66),
		NumberSequenceKeypoint.new(0.25, 0.73),
		NumberSequenceKeypoint.new(0.75, 0.87),
		NumberSequenceKeypoint.new(1, 1),
	}),
}

return DeepFreeze(BarStyle)

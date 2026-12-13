--!strict
-- Config/RevealChest (L-894, VFX-011 v5 d'Astra validée par Clément le 13/12 ; Features.UnboxChestV5 / UnboxChestV5Dev ;
-- Controllers/Reveal/ChestPlan et Reveal/Chest) : l'ouverture du colis « v5 » telle que la partition de la démo
-- tools/clement/colis_ouverture_v11_demo.luau la joue (docs/claude/vfx/VFX-011_ouverture_astra.md, section « v5 ·
-- Silhouettes et textes du LAB », qui fait foi). Valeurs recopiées de la démo, jamais inventées : les durées communes
-- (Intro, LuckPop.Time, CounterSteps, Overexpose, React.Time, ItemRoll.FeintPause, Land, Slow.MinInterval, Crate.ItemGrow,
-- TopHold, PlainHold, RevealVfx.Milestones…) restent lues dans Config/Unbox et Config/ShelfOpen, comme la démo les lit.
-- Tables indexées par le rang de la rareté (Config/Rarities, Order : Commun 1 … Secret 7 ; au-delà, la dernière case).
-- Tout est décoratif et local : la rareté, l'objet, la luck, la cote finale, le poids et le revenu viennent du serveur.

local DeepFreeze = require(script.Parent.DeepFreeze)

local RevealChest = {
	-- Premier contact (s depuis le début de la scène) et durée de la glissade du colis (au plus Config/Unbox.New.Intro).
	FirstHit = 0.75,
	IntroMax = 0.38,
	-- Rythme par rareté (démo : tempo) : Slice = durée la plus longue d'un palier de luck ; Slows = attentes du ralenti
	-- (chacune au plus ItemRoll.Slow.MinInterval) ; Land = tenue du gagnant (au plus ItemRoll.Land) ; Color = tenue de
	-- la couleur (s) avant que l'objet tourne et se pose.
	Tempo = {
		{ Slice = 0.25, Slows = {}, Land = 0, Color = 0.10 }, -- Commun
		{ Slice = 0.30, Slows = {}, Land = 0, Color = 0.10 }, -- Peu commun
		{ Slice = 0.40, Slows = { 0.14 }, Land = 0, Color = 0.12 }, -- Rare
		{ Slice = 0.48, Slows = { 0.16 }, Land = 0.12, Color = 0.14 }, -- Épique
		{ Slice = 0.58, Slows = { 0.12, 0.16 }, Land = 0.16, Color = 0.16 }, -- Légendaire
		{ Slice = 0.70, Slows = { 0.14, 0.18 }, Land = 0.18, Color = 0.18 }, -- Mythique
		{ Slice = 0.90, Slows = { 0.10, 0.14, 0.18 }, Land = 0.20, Color = 0.20 }, -- Secret
	},
	-- Mise en scène « forte » (feinte avant l'ouverture, second éclair, paliers forts) à partir de ce rang, sauf objet
	-- tout petit (UnboxPlan.crateTarget).
	StrongFrom = "Mythic",
	-- Capot : à chaque coup il saute sur sa charnière arrière de LidHopBase + LidHopStep × coup degrés (5, 8, 11, 14°) et
	-- retombe ; à l'ouverture il passe à LidOpen° (en OpenRise de la course), revient à LidBack° (jusqu'à OpenBack), puis
	-- se pose à LidRest°.
	LidHopBase = 2,
	LidHopStep = 3,
	LidOpen = 108,
	LidBack = 101,
	LidRest = 104,
	OpenRise = 0.72,
	OpenBack = 0.88,
	-- Index : silhouettes noires (une à la fois, la dernière = l'objet gagné) et appâts (la forme reste, le chiffre se
	-- bloque), par rang. Durées relatives : gagnant Winner, appât Bait, autres 1 + Step × (rang dans la série − 1) ; une
	-- forme non appât monte sur Rise de sa durée, un appât sur toute sa durée avant de tenir.
	Shapes = { 3, 4, 4, 5, 6, 7, 6 },
	Baits = { 0, 0, 1, 1, 2, 2, 2 },
	ShapeWeight = { Winner = 2.15, Bait = 1.28, Step = 0.08, Rise = 0.62 },
	-- Le colis disparaît dès l'arrivée des silhouettes, en HideTime s (liaison L-894, « point à vérifier » : la petite
	-- caisse visible sous les silhouettes doit partir). false = la démo telle que filmée (le colis recule et rapetisse
	-- jusqu'à la rupture).
	ShapesHideCrate = true,
	HideTime = 0.12,
	-- Rupture : fragments (10 + 3 × rang), éclats (Shards), confettis de la couleur (Confetti), par rang.
	FragmentsBase = 10,
	FragmentsPerRank = 3,
	Shards = { 0, 0, 3, 5, 8, 14, 18 },
	Confetti = { 3, 4, 6, 9, 13, 18, 22 },
	LowEndShare = 0.5, -- téléphone faible (ShatterController.IsLowEnd) : fragments, éclats et confettis × cette part
	-- Sons (Assets/Sounds, déjà là) : un seul à la fois, le suivant coupe le précédent ; volumes de la démo.
	-- Source = durée du fichier (s, mesurée par Astra le 13/12 : TimeLength), prise tant que le son n'est pas chargé.
	Sounds = {
		Slide = { Name = "Unbox_BoxSlide", Source = 0.699, Volume = 0.22, Turn = 0.13, TurnLength = 0.20 },
		Kick = { Name = "Unbox_Kick", Source = 0.297, Volumes = { 0.30, 0.36, 0.43, 0.50 }, First = 0.08, Open = 0.62, Class = 0.32 },
		Tick = { Name = "UI_Click_Tick", Source = 0.034, Volume = 0.18 },
		Odds = { Name = "Unbox_OddsTick", Source = 0.133, Base = 0.10, PerStep = 0.02, Shape = 0.145, ShapeLength = 0.024, Length = 0.035, MaxPerStep = 3 },
		Creak = { Name = "Unbox_CrowbarCreak", Source = 1.385, Volume = 0.38, Lengths = { 0.18, 0.18, 0.23, 0.23, 0.28, 0.28, 0.28 } },
		Suspense = { Name = "Unbox_Suspense", Source = 4.459, Volume = 0.22, Max = 0.12 },
		Smoke = { Name = "Unbox_Smoke", Source = 1.119, Volume = 0.20, Max = 0.20 },
		Reveal = { Name = "Reveal_LandColossal", Source = 4.992, Volume = 0.64, PerRank = 0.025 },
		Cash = { Name = "Cash_Collect", Source = 0.900, Volume = 0.29, Short = 0.20, Long = 0.33 },
	},
	-- Textes de l'essai 4 du LAB (tools/clement/ouverture_lab_v4.luau, repris par la démo) : repli du code quand l'écran
	-- modèle Assets/UI/UI_ChestOpen de Clément n'est pas posé (Contract/UI). Taille en px à l'échelle 1 (écran de
	-- référence RefHeight × RefWidth) ; Stroke = contour (épaisseur Thickness × taille), Shadow = décalage de l'ombre
	-- (× 0,7 × taille) ; couleurs : dégradé vertical à 3 points.
	Text = {
		Font = "rbxasset://fonts/families/Montserrat.json",
		RefHeight = 960,
		RefWidth = 990,
		Thickness = 0.12,
		Name = { Size = 40, Stroke = "160F14", Shadow = 0.12, Colors = { "FFFFFF", "FFF9EA", "FFF3D6" } },
		Rarity = { Size = 68, Stroke = "482500", Shade = "351900", Shadow = 0.21, Colors = { "FFF9CF", "FADF9F", "F4C579" } },
		Class = { Size = 69, Stroke = "16071B", Shadow = 0.19, Colors = { "F7ABE3", "EE8BCF", "E66ABB" } },
		Weight = { Size = 45, Stroke = "140617", Shadow = 0.16 },
		Income = { Size = 54, Stroke = "140617", Shadow = 0.16, Y = 0.91 },
		Luck = { Size = 55, Stroke = "140617", Shadow = 0.16, Y = 0.135, Clover = 70, Gap = 40 },
		Odds = { Size = 45, Stroke = "0F0A1E", Y = 0.761, Plate = "5E5878", PlateAlpha = 0.86 },
		-- Cote : blanc, puis lavande, puis or selon l'avancement de l'index (seuils Lavender, Gold).
		OddsColors = {
			White = { "FFFEFF", "FFFEFF", "FFFEFF" },
			Lavender = { "F6EBFF", "EAE0FA", "DDD5F6" },
			Gold = { "FFE0AA", "F6D097", "EFC185" },
			Lavender_At = 0.33,
			Gold_At = 0.65,
		},
		Entry = 1.4, -- entrée à × (1 + Entry), revenue à 1 en EntryTime s (Cubic Out) après une image
		EntryTime = 0.2,
		LuckBump = 0.14, -- impulsion de la luck à chaque palier
		OddsBump = 0.04, -- impulsion de la cote à chaque changement
		WeightAttack = 1.13, -- retour 8 de Clément : attaque du ressort du poids à +13 %
		WeightScale = { 1, 1, 1, 1, 1.17, 1.24 }, -- taille du poids par couleur (RevealVfx.WeightColors)
		StackHeight = 174, -- px : hauteur de la pile nom / rareté / poids (sans classe)
	},
	-- Trèfle unique (Decal FX_Clover_Single 127876663591185 de Clément) : texture lue sur Assets/FX/<Clover> (son Texture),
	-- sinon sur la pluie de trèfles (FX_Event_Cloverfall/RainCell/Clover_Main, comme la démo), sinon Fallback.
	Clover = "FX_Clover_Single",
	CloverRain = { "FX_Event_Cloverfall", "RainCell", "Clover_Main" },
	CloverFallback = "rbxassetid://115034674544322",
	-- Écran modèle facultatif de Clément (Assets/UI) ; absent : les textes du code ci-dessus.
	Screen = "UI_ChestOpen",
	-- Effets clonés (Assets/FX, tous facultatifs : absents, rien).
	Fx = {
		Column = "FX_Unbox_RevealColumn", -- Envelope (texture des contre-jours), Glitter, Stars
		Ambient = "FX_Unbox_Ambient", -- Sparkles4
		Confetti = "FX_ShelfReveal", -- Confetti
		Chips = "FX_Unbox_Chips", -- ChipDust (fumée de la rupture)
	},
	SmokeTexture = "rbxasset://textures/particles/smoke_main.dds",
	-- Caméra (démo) : FOV de Config/Unbox.Cinema.Camera, recul et visée ; orbite de Cinema.V2.OrbitMax.
	Camera = { Near = 7.5, MinOpen = 6.6, MinItem = 5.6, Zoom = 3 },
	-- Chez les spectateurs : ni textes, ni sons, ni caméra ; la scène 3D seule.
}

export type RevealChest = typeof(RevealChest)

return DeepFreeze(RevealChest)

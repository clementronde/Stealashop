--!strict
-- Vitre d'un présentoir (Cantin, 21/12, réserve : « une boule de verre » à casser avant de prendre l'objet). Achetée dans
-- Upgrades (compétence « DisplayGlass » de Config/SkillTree, onglet Defense). Sous Features.DisplayGlass / DisplayGlassDev.
-- Lu par DisplayGlassService (serveur : vitres, coups, casse), DisplayGlassController (client : éclats et sons) et le bloc
-- DisplayGlass de Config/SkillTree (Labels, Effects).
--
-- Toutes les valeurs sont des V0 (22/12), à valider par Cantin. Unités : studs, secondes, coups.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Level = {
	Items: number, -- objets protégés : les plus gros revenus exposés
	Hits: number, -- coups pour casser une vitre
}

-- Coups comptés un par un, comme la porte (L-163 : la force ne sert qu'aux vitrines PNJ) : la puissance des armes va de 1 à
-- 200 000 et change de ×47 dans une même zone, des PV en dégâts casseraient en 1 coup ou jamais. 3 à 6 coups pour tous,
-- soit 0,4 à 1 s à 5 coups par seconde (Balance.Hit.MaxHitsPerSecond). V0.
local Levels: { Level } = {
	{ Items = 1, Hits = 3 },
	{ Items = 2, Hits = 3 },
	{ Items = 3, Hits = 4 },
	{ Items = 5, Hits = 5 },
	{ Items = 8, Hits = 6 },
}

local Effects: { number } = {}
local Labels: { [number]: string } = { [0] = "none" }
for level, entry in Levels do
	Effects[level] = entry.Items
	Labels[level] = `{entry.Items} {if entry.Items == 1 then "item" else "items"}, {entry.Hits} hits`
end

local DisplayGlass = {
	SkillId = "DisplayGlass",
	Levels = Levels,
	Effects = Effects, -- pour Config/SkillTree
	Labels = Labels, -- pour Config/SkillTree (V0)

	-- Une vitre cassée le reste jusqu'à la fermeture de la boutique (porte refaite : 30 s après la casse, ou dès que le
	-- voleur est sorti par le propriétaire), ou une nouvelle casse de la porte. Rien à régler ici : c'est StealOpen.

	-- Textes (anglais). V0.
	BlockedText = "Break the glass first!", -- prise tentée sur un objet encore sous sa vitre
	HintText = "This item is under glass: hit it to break it!", -- une fois par vol, près d'une vitre
	HintDistance = 12, -- du joueur au bord de la vitre

	-- Vitre autour de l'objet : boîte de l'objet × Fill, plus Margin de chaque côté ; hauteur : boîte + Headroom (flottement et
	-- saut de Config/DisplayMotion : 0,6 + 0,3 + 0,9), puis Margin. MinSize sur chaque axe.
	Fill = 1.12,
	Margin = 0.4,
	Headroom = 1.8,
	MinSize = 3,

	-- Modèle de Clément : WIN_Plot_DisplayGlass, dans ReplicatedStorage/Assets (n'importe quel sous-dossier). Absent : bulle V0
	-- du code, signalée par FallbackSignal.
	--   Root (PrimaryPart) : pavé invisible, boîte de référence ; le code étire chaque pièce, axe par axe, de Root à l'objet ;
	--   Intact (Model)     : le verre ; caché à la casse ;
	--   Cracks (Model)     : Crack_01, Crack_02… montrées l'une après l'autre avec les coups (facultatif) ;
	--   Shards (Model)     : Shard_01… projetées chez chaque joueur à la casse (facultatif) ;
	--   toute autre pièce  : reste après la casse (le socle, facultatif).
	AssetName = "WIN_Plot_DisplayGlass",
	RootName = "Root",
	IntactName = "Intact",
	CracksName = "Cracks",
	ShardsName = "Shards",
	-- Repli : une bulle SmoothPlastic (le matériau Glass cache les particules et les objets transparents derrière lui).
	FallbackColor = Color3.fromRGB(191, 230, 255), -- Shatter.GlassColor
	FallbackTransparency = 0.72,
	FallbackShards = 14,

	-- Dossier des vitres et attributs posés par le serveur sur chaque vitre, lus par le client.
	FolderName = "DisplayGlass", -- dans Workspace
	HitsAttribute = "GlassHits", -- coups restants
	MaxHitsAttribute = "GlassMaxHits",
	BrokenAttribute = "GlassBroken",
	ItemAttribute = "UnderGlass", -- sur l'objet exposé (DisplayItem_xx) : true tant que sa vitre tient, boutique ouverte au vol

	-- Éclats (client seulement).
	ShardSpeedMin = 8,
	ShardSpeedMax = 18,
	ShardUp = 10,
	ShardLife = 1.6,
	ShardFade = 0.4,
	FxDistance = 120, -- plus loin de la caméra : ni éclats ni son

	-- Sons déjà dans le jeu (Assets/Sounds, Config/Shatter.Sounds) : ceux de la vitrine.
	HitSound = "Glass_Hit",
	BreakSounds = { "Glass_BreakShatter", "Glass_BreakDebris" },
	HitPitchRise = 0.35, -- hauteur du son en plus au dernier coup
}

return DeepFreeze(DisplayGlass)

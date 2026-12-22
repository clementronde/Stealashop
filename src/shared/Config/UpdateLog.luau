--!strict
-- Journal des mises à jour (Cantin 21/12 : « onglet Mises à jour, anciennes comprises » ; Features.UpdateLogTab). Lu par
-- UpdateLogController (écran UI_UpdateLog). Texte en anglais, du point de vue du joueur, 3 à 6 lignes par mise à jour.
--
-- La plus récente en premier. Aucune date. À chaque publication PROD qui change quelque chose pour le joueur : ajouter une
-- entrée EN TÊTE, avec seulement ce qui est allumé. Sources des entrées ci-dessous : docs/claude/publications.md, git entre
-- deux publications, docs/claude/RESERVE-prochaines-MAJ.md (section H).

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Update = { Number: number, Title: string, Lines: { string } }

local List: { Update } = {
	{
		-- Prochaine publication (Réserve, H1) : à relire juste avant de publier.
		Number = 6,
		Title = "Fair Start",
		Lines = {
			"New players can't be robbed for their first 15 minutes, or until they break another player's door",
			"Zone 2 and Zone 3 open much sooner",
			"Bring back a new rarity from a zone for the first time and get bonus Speed",
			"Huge items are smaller and see-through when carried, and your camera zooms out with them",
			"Workers now repair every broken window",
			"Thieves escaping through your window? You can jump out after them",
		},
	},
	{
		Number = 5,
		Title = "Smooth Night",
		Lines = {
			"The game runs smoother, especially on phones and tablets",
			"Item Rain falls smoothly for everyone",
			"Less lag when you carry items",
		},
	},
	{
		Number = 4,
		Title = "Lucky Night",
		Lines = {
			"All your Luck bonuses now add up",
			"See your odds with and without your Luck before you open a box",
			"One click places your locked item on the floor of your shop",
			"Arrows on the ground lead you home after a steal",
			"Play with a controller",
			"New weekly leaderboard: Top Robux Week",
		},
	},
	{
		Number = 3,
		Title = "The Big Smash",
		Lines = {
			"A brand new box opening, with a timing game to raise your chances",
			"Big items smash through the store when you open and carry them",
			"Lock your shop with thieves inside to trap them until they break out",
			"Like other players' shops",
			"Exclusive Crate in the Robux Shop",
			"Dragon Egg as the day 7 reward",
		},
	},
	{
		Number = 2,
		Title = "Upgrade Time",
		Lines = {
			"New Upgrades menu: Defense, Attack and Money",
			"Anyone can hit a thief who leaves a shop with a stolen item",
			"A free gift for joining our group",
			"VIP pass, Cash tiers and Speed packs",
			"Sleeping Guards boost: every guard falls asleep for 60 seconds",
			"Feedback box in the lobby: tell us what to fix",
		},
	},
	{
		Number = 1,
		Title = "Grand Opening",
		Lines = {
			"Break into stores across 6 zones and outrun the guard",
			"Show your items in your shop and earn cash every second",
			"Rob other players, and defend your own shop",
			"Train on your treadmill to run faster",
			"At night the street closes and the stores fill up again",
			"Watch out for the truck, the armored van and Item Rain",
		},
	},
}

return DeepFreeze({ List = List })

--!strict
-- Décor sans collision (Cantin, 14/12 : « tout ce qui est stand de fruits, stand de t-shirts, stand fresh veg, les bancs,
-- tout ça, même les poteaux […] On se prend le truc dedans, ça nous arrête net et on se fait attraper ») : la règle qui
-- dit quelles pièces de Workspace/Map perdent leur collision. Lu par DecorCollideService (serveur), à son Start et pour
-- chaque pièce ajoutée ensuite sous la map. Interrupteur : Features.DecorNoCollide (PROD) / DecorNoCollideDev (DEV).
--
-- Une pièce (BasePart, CanCollide vrai) de Workspace/Map perd sa collision (CanCollide = false ; CanQuery et CanTouch
-- gardés) quand elle-même ou l'un de ses ancêtres sous Map a un nom qui suit un motif de Names, et qu'aucun d'eux (elle
-- comprise) n'est protégé :
--   - nom qui suit un motif de Keep (assets du contrat, exceptions du décor) ;
--   - tag du contrat (Contract/Tags.List et Tags.CodeTags), sauf ceux de DecorTags (tags purement visuels du décor).
-- Jamais un chemin : un modèle déplacé ou copié garde sa règle. Motifs Lua ancrés (^ début, $ fin du nom).
--
-- Cantin, 14/12 (précision) : « tu ne dois pas retirer la collision de tout […] les parasols, les petits poteaux en
-- plein milieu de la map, tout ça. […] si jamais tu as un doute, tu ne fais pas, tu me demandes ». Names ne garde donc
-- que le décor clairement cosmétique ; un décor douteux (cachette, appui, mur, sur quoi on monte) n'y entre qu'après
-- son accord : ajouter son motif ici suffit (patinoire et sapin de la zone 3, soucoupe, robot, fusée et rochers de la
-- zone 5, abribus, clôtures, statues, arbres et rochers du jardin du hub : en attente au 14/12).
-- Inventaire de la place DEV (lecture, 13/12) : 283 pièces coupées, toutes du décor ci-dessous ; sols, routes,
-- trottoirs, murs, façades, magasins, parcelles, comptoirs du hub, roue, statues des classements, navires : intacts.
-- Pour Clément : un petit décor cosmétique neuf a CanCollide coupé dans son modèle (CLAUDE.md, Modèles).

local DeepFreeze = require(script.Parent.DeepFreeze)

local DecorCollide = {
	-- Décor cosmétique (modèle, dossier ou pièce ; tout ce qu'il contient suit).
	Names = {
		"^Etal", -- zone 1 : étals du marché (fruits, t-shirts, Fresh Veg…) ; zone 3 : étals du marché de Noël
		"^Banc$", -- zone 1 : bancs du marché
		"^Terrasse_", -- zone 1 : terrasses du café et de la boulangerie (petites tables, chaises, parasols)
		"^Fanions$", -- zone 1 : mâts des fanions du marché, plantés dans la rue
		"^Lamp_", -- zone 1 : lampadaires de la rue (poteau et socle)
		"^Poubelle", -- zone 1 : poubelle du trottoir (Poubelle_Retrait, la cuve seule ; les dalles voisines n'en sont pas)
		"^ENV_Prop_Bench$", -- jardin du hub : bancs
		"^ENV_Prop_LampPost$", -- jardin du hub : lampadaires
		"^ENV_Prop_Planter_Marble$", -- jardin du hub : jardinières de marbre (4 studs)
	},
	-- Jamais coupés, même dans un décor de Names : assets du contrat (magasins PNJ et leurs enfants Window, Door, Shutter,
	-- Bounds…, parcelles, objets, colis, outils). Ajouter ici le nom d'un décor qu'on veut garder solide.
	Keep = {
		"^STORE_",
		"^PLOT_",
		"^ITM_",
		"^BOX_",
		"^TOOL_",
	},
	-- Tags du contrat qui ne protègent pas : purement visuels, posés sur du décor (WindSway : jardinières et arbres du
	-- jardin du hub, déco qui balance au vent, pas encore lu par le code, L-322).
	DecorTags = { "WindSway" },
	-- Pièces examinées entre deux pauses au démarrage (task.wait) : la map compte environ 45 000 instances.
	BatchSize = 2000,
}

export type DecorCollide = typeof(DecorCollide)

return DeepFreeze(DecorCollide)

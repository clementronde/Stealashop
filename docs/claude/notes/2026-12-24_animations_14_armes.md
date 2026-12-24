# 14 armes neuves des zones 7 à 12 : animations (texte pour la liaison, sans numéro)

**EN REPRISE (24/12, 22 h 45) : Clément veut des attaques propres à chaque arme. Les noms de modèles en bas de page restent bons ; les coups, durées et lignes de contrat ci-dessous vont changer.** 112 animations, toutes neuves : pour chaque arme, une attente et trois coups, chacun en deux versions (haut du corps pour marcher, `_Full` corps entier à l'arrêt).
Toutes à UNE main, la droite (Clément, 24/12), sur la base des coups déjà validés ; exceptions validées par Clément : les baguettes, une dans chaque main, et le bélier, porté à deux bras. Aucune réaction de joie.

## 1. Les armes
| Arme | Main | Part des coups de | Caractère |
| --- | --- | --- | --- |
| Mochi Mallet | une, la droite | coups neufs | Il pilonne ; au troisième coup le mochi reste collé à la vitre : il tire, ça lâche d'un coup. |
| Giant Nigiri | une, la droite | coup neuf, poêle, tiki | Trop lourd pour lui : le sushi tombe de tout son poids et rebondit. |
| Giant Chopsticks | une baguette dans chaque main | poêle (en miroir pour la gauche), coup neuf | Droite, gauche, puis les deux se referment sur la vitre, serrent et soulèvent la bouchée. |
| Cat Paw | une, la droite | poêle, coup neuf | Une gifle, trois petites griffures très rapides, un revers. |
| Rope Toy | une, la droite | coup neuf, tiki | Une vraie corde molle : lasso, fouet par-dessus la tête, arrachée vers le ciel. |
| Viking Mug | une, la droite | coups neufs | Revers de taverne ; « santé ! », il lève la chope puis trinque deux fois contre la vitre, bras tendu ; elle glisse sur le comptoir. |
| Viking Shield | une, la droite | poêle, pied-de-biche, coup neuf | Une porte dans la figure, la charge d'épaule, la trappe qu'il relève d'un coup. |
| Bearded Axe | une, la droite | hache d'obsidienne, coup neuf | La lame tranche ; au crochet elle s'accroche à la vitre et il l'arrache vers lui. |
| Mummy Fist | une, la droite | pied-de-biche, tiki, poêle | Le gant part comme un ressort et rebondit encore deux fois. |
| Jackal Sceptre | une, la droite | coups neufs, machette | Le sceptre désigne la cible, puis frappe ; la gueule pique d'en haut. |
| Sword And Shield | droite, bouclier à gauche | machette, pied-de-biche | Le chevalier : il pare, l'écu s'ouvre, la lame pique. |
| Battering Ram | deux | coups neufs | Le tronc pend sous ses deux mains, il court dans la vitre avec. |
| Lobster Claw | une, la droite | coups neufs | La pince mord d'un quart de tour, puis le crabe arrache de côté, tout le corps basculé à droite. |
| Hammerhead | une, la droite | coups neufs | Tenu par la queue, le requin mord et secoue ; il part aussi en torpille. |

## 2. `Config/Tools`
| Id | `Idle` | `HitAnimations` | `Impact` | Durée | `HitAnimation` (repli) |
| --- | --- | --- | --- | --- | --- |
| `MochiMallet` | `MochiMallet` | `Hit_Mochi_Pound`, `Hit_Mochi_Side`, `Hit_Mochi_Stick` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `GiantNigiri` | `GiantNigiri` | `Hit_GiantNigiri_Slam`, `Hit_GiantNigiri_Side`, `Hit_GiantNigiri_Heave` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `GiantChopsticks` | `GiantChopsticks` | `Hit_Chopsticks_Right`, `Hit_Chopsticks_Left`, `Hit_Chopsticks_Both` | 0,133 s | 0,40 s | `HitWindow` |
| `CatPaw` | `CatPaw` | `Hit_CatPaw_Slap`, `Hit_CatPaw_Scratch`, `Hit_CatPaw_Backhand` | 0,133 s | 0,40 s | `HitWindow` |
| `RopeToy` | `RopeToy` | `Hit_RopeToy_Whirl`, `Hit_RopeToy_Lash`, `Hit_RopeToy_Tug` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `BeerTankard` | `BeerTankard` | `Hit_Tankard_Backhand`, `Hit_Tankard_Cheers`, `Hit_Tankard_Pound` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `VikingShield` | `VikingShield` | `Hit_Shield_Bash`, `Hit_Shield_Charge`, `Hit_Shield_Swipe` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `BeardedAxe` | `BeardedAxe` | `Hit_BeardedAxe_Cleave`, `Hit_BeardedAxe_Hook`, `Hit_BeardedAxe_Reap` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `MummyFist` | `MummyFist` | `Hit_Mummy_Punch`, `Hit_Mummy_Hammerfist`, `Hit_Mummy_Backfist` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `JackalSceptre` | `JackalSceptre` | `Hit_Jackal_Smash`, `Hit_Jackal_Bite`, `Hit_Jackal_Sweep` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `SwordAndShield` | `SwordAndShield` | `Hit_Knight_Slash`, `Hit_Knight_Thrust`, `Hit_Knight_Rise` | 0,133 s | 0,40 s | `HitWindow` |
| `BatteringRam` | `BatteringRam` | `Hit_Ram_Ram`, `Hit_Ram_Swing`, `Hit_Ram_Heave` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `LobsterClaw` | `LobsterClaw` | `Hit_Lobster_Smash`, `Hit_Lobster_Pinch`, `Hit_Lobster_Side` | 0,267 s | 0,60 s | `HitWindowHeavy` |
| `Hammerhead` | `Hammerhead` | `Hit_Shark_Swing`, `Hit_Shark_Dive`, `Hit_Shark_Ram` | 0,267 s | 0,60 s | `HitWindowHeavy` |

- `FullHits = true` et `Before = {}` pour toutes, comme `FishBone`. Attentes : `ToolIdle_<Idle>` et `ToolIdle_<Idle>_Full`.
- Marqueurs `SwingStart` et `Impact` sur chaque coup, aucun sur les attentes. Priorité Action, attentes en boucle.

## 3. Ce qui est neuf
- **SwordAndShield, une seule arme** : le bouclier est la pièce `Shield`, reliée au `Handle` par le Motor6D `Shield`. Nos animations portent le bouclier sur la main gauche, image par image. **Une de nos animations doit donc toujours jouer quand elle est en main** (attente en boucle, à l'arrêt comme en marche), sinon le bouclier retombe sur l'épée. Aucun code de plus, aucune physique, ne pas renommer la pièce ni le Motor6D. Les attentes haut du corps de l'épée et des baguettes animent les DEUX bras ; toutes les autres seulement le bras droit (et le bélier les deux).
- **GiantChopsticks, une baguette dans chaque main** : même principe que le bouclier. `Handle` = la baguette droite, `Baguette_2` = la gauche, reliée au `Handle` par le Motor6D `Baguette_2` et portée sur la main gauche par nos animations. Les trois coups forment une phrase : droite, gauche, les deux. **Si le code le permet, les jouer dans cet ordre** au lieu du tirage au hasard ; au hasard, chaque coup marche aussi seul. Un seul `Impact` par animation, y compris pour les deux ensemble (les deux baguettes touchent sur la même image) : rien à changer aux dégâts.
- **BatteringRam** : la main gauche tient la 2e boucle, posée par nos animations. L'attente doit donc jouer en boucle dès que l'arme est en main, course comprise, comme pour l'épée et les baguettes.
- **MummyFist** est un gant : `Grip` à 90°, dans l'axe de l'avant-bras.
- **RopeToy, une corde molle** : dix pièces en file, reliées par des Motor6D du même nom que la pièce (`Handle` > `Corde_1` > … > `Corde_8` > `Noeud`), `Grip` à 90°. Le balancement et l'onde du fouet sont écrits dans nos animations : aucune physique, aucun code, aucun réseau. **Une de nos animations doit toujours jouer quand elle est en main**, sinon la corde devient droite. C'est le nœud qui touche la vitre, à l'instant de `Impact`.
- **Un coup signature par arme** : chaque arme a un geste qu'aucune autre n'a (fin de geste après `Impact` : rebond, secousse, arrachage). Un seul `Impact` par coup, rien à changer aux dégâts. **BeerTankard passe en coup lourd** : 0,60 s, `Impact` à 0,267 s, `HitWindowHeavy`.
- **Portée** : aucune valeur à changer. À l'`Impact`, le bout de l'arme est entre 3,1 et 5,6 studs devant le joueur (corps entier), sous la portée du code (`Balance.Hit.Range`, 8 studs ; `Bat.Range`, 7 studs). Le code ne replace pas le joueur : collé à la vitre, toute arme passe au travers, comme aujourd'hui.
- **Mémoire** : ces 112 animations s'ajoutent à celles du joueur. Un `Animator` garde 256 pistes au plus : ne charger que l'arme en main, et libérer les pistes de la précédente.

## 4. `Contract/Animations.luau`, liste du joueur
```lua
	{ Name = "Hit_Mochi_Pound", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Mochi_Pound_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Mochi_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Mochi_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Mochi_Stick", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Mochi_Stick_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_MochiMallet", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_MochiMallet_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_CatPaw_Backhand", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_CatPaw_Backhand_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_CatPaw_Scratch", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_CatPaw_Scratch_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_CatPaw_Slap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_CatPaw_Slap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_CatPaw", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_CatPaw_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Shield_Bash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shield_Bash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shield_Charge", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shield_Charge_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shield_Swipe", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shield_Swipe_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_VikingShield", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_VikingShield_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_BeardedAxe_Cleave", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_BeardedAxe_Cleave_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_BeardedAxe_Hook", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_BeardedAxe_Hook_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_BeardedAxe_Reap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_BeardedAxe_Reap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_BeardedAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_BeardedAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Jackal_Bite", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Jackal_Bite_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Jackal_Smash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Jackal_Smash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Jackal_Sweep", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Jackal_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_JackalSceptre", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_JackalSceptre_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Shark_Dive", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shark_Dive_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shark_Ram", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shark_Ram_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shark_Swing", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shark_Swing_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_Hammerhead", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Hammerhead_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_GiantNigiri_Heave", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_GiantNigiri_Heave_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_GiantNigiri_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_GiantNigiri_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_GiantNigiri_Slam", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_GiantNigiri_Slam_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_GiantNigiri", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_GiantNigiri_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Knight_Rise", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Knight_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Knight_Slash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Knight_Slash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Knight_Thrust", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Knight_Thrust_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_SwordAndShield", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_SwordAndShield_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Tankard_Backhand", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tankard_Backhand_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tankard_Cheers", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tankard_Cheers_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tankard_Pound", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tankard_Pound_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_BeerTankard", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_BeerTankard_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Lobster_Pinch", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Lobster_Pinch_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Lobster_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Lobster_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Lobster_Smash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Lobster_Smash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_LobsterClaw", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_LobsterClaw_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Mummy_Backfist", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Mummy_Backfist_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Mummy_Hammerfist", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Mummy_Hammerfist_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Mummy_Punch", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Mummy_Punch_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_MummyFist", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_MummyFist_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Ram_Heave", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Ram_Heave_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Ram_Ram", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Ram_Ram_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Ram_Swing", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Ram_Swing_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_BatteringRam", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_BatteringRam_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Chopsticks_Both", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Chopsticks_Both_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chopsticks_Left", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Chopsticks_Left_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chopsticks_Right", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Chopsticks_Right_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_GiantChopsticks", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_GiantChopsticks_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_RopeToy_Lash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_RopeToy_Lash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_RopeToy_Tug", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_RopeToy_Tug_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_RopeToy_Whirl", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_RopeToy_Whirl_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_RopeToy", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_RopeToy_Full", Loop = true, Priority = "Action" },
```

## 5. Test à ajouter à « Tests à faire » (sans numéro)
- Cantin, DEV, 2 joueurs | Armes des zones 7 à 12 : Préparer : se donner les 14 armes, un 2e joueur à 15 studs. Faire : pour chacune, attendre 5 s, courir, frapper une vitrine en marchant puis à l'arrêt. Observer : sur les deux écrans, l'arme reste dans la main, le coup part au bon moment, le bouclier suit la main gauche. Problème si : le bouclier est sur l'épée, une arme traverse le corps, ou les jambes s'arrêtent en frappant pendant la marche. Déjà vérifié : articulations, poignets, 0,2 stud entre l'arme et le corps, marqueurs et boucles, image par image, par calcul.


## Noms des modèles (`Assets/Tools`)
| `Id` | Modèle |
| --- | --- |
| `MochiMallet` | `TOOL_MailletMochi` |
| `GiantNigiri` | `TOOL_NigiriGeant` |
| `GiantChopsticks` | `TOOL_BaguettesGeantes` |
| `CatPaw` | `TOOL_PatteDeChat` |
| `RopeToy` | `TOOL_CordeANoeuds` |
| `BeerTankard` | `TOOL_ChopeViking` |
| `VikingShield` | `TOOL_BouclierViking` |
| `BeardedAxe` | `TOOL_HacheBarbue` |
| `MummyFist` | `TOOL_PoingMomie` |
| `JackalSceptre` | `TOOL_SceptreChacal` |
| `SwordAndShield` | `TOOL_EpeeEtBouclier` |
| `BatteringRam` | `TOOL_BelierDeSiege` |
| `LobsterClaw` | `TOOL_PinceDeHomard` |
| `Hammerhead` | `TOOL_RequinMarteau` |

# Sons que le code cherche et ne trouve pas (26/12, 15 h, DEV v3111)

Pour Clément. Relevé des noms écrits dans `src/`, comparés aux `Sound` de `ReplicatedStorage/Assets/Sounds` et `Assets/Music` de la place ouverte. **Un son posé avec ce nom exact se joue tout de suite, sans rien changer au code.** Le sous-dossier est libre. Le volume et le départ sont ceux de ton objet `Sound`. Personne n'a écouté : c'est une lecture, pas un essai.

**53 noms, plus un coup par arme et une musique par événement.**

## D'abord : la première demi-heure

| Nom | Quand |
|---|---|
| `Guard_Notice` | le vigile te repère |
| `Heist_Alarm` | l'alarme du magasin, vitrine cassée |
| `Heist_ServerWin` | un autre joueur ramène un bel objet |
| `Reward_Claim` | récompense réclamée (quête, code, Index) |
| `Tuto_Reward` | écran « YOU GOT A HOVERBOARD » |
| `Gift_Unlock` | l'objet offert se débloque |
| `NextPurchase_Pop` | « tu peux acheter » apparaît |
| `Badge_Pop` | une pastille « ! » apparaît |
| `Index_New` | nouvel objet dans l'Index |
| `Item_Remove` | objet retiré du présentoir |
| `Shop_Lock` | le verrou de la boutique se ferme |
| `Tab_Switch` | changement d'onglet |
| `Tier_Up` | « ZONE n UNLOCKED! » |
| `Wheel_Tick` | la roue tourne, un tic par case |
| `Cash_Whoosh`, `Cash_Tick` | les billets partent, puis arrivent au compteur |
| `UI_Error_InventoryFull` | « INVENTORY FULL! » (aujourd'hui `UI_Deny`) |
| `Passerby_Shout` | un passant crie |
| `Guard_Hum_1`, `Guard_Hum_2`, `Guard_Hum_3` | le vigile sifflote : `GuardWhistleSound` est éteint, je l'allume quand les sons sont posés |
| `Guard_Snore` | le vigile dort |
| `Repair_Hammer` | les ouvriers réparent la vitre |

## Verrou, duel, home run, police

| Nom | Quand |
|---|---|
| `Duel_Start` | l'écran de duel s'ouvre |
| `Duel_Tick` | chrono du verrou, un tic par seconde pendant les 15 s |
| `Duel_Win`, `Duel_Lose` | fin du verrou |
| `HomeRun_Launch`, `HomeRun_Flight` | le coup, puis le vol |
| `HomeRun_Glass`, `HomeRun_Wall` | il traverse la vitre, ou le mur |
| `HomeRun_Star`, `HomeRun_Crash` | l'étoile (frappeur), la chute (éjecté) |
| `Police_Cage` | la porte de la cage se ferme |

## Nuit

| Nom | Quand |
|---|---|
| `Night_Warning` | la nuit arrive |
| `Alarm_Broken` | l'alarme de la boutique est en panne |
| `NightQuest_Win`, `NightQuest_Lose` | verdict à l'aube |

## Événements

| Nom | Quand |
|---|---|
| `Event_Start` | début d'un événement sans son à lui |
| `Event_CloverStart`, `Event_MoneyStart`, `Event_Storm` | début de Cloverfall, Money Rain, Speed Storm |
| `Event_DiscoEnd` | fin du Disco |
| `Event_CrateLand` | une caisse tombée touche le sol |
| `Volcano_Rumble`, `Volcano_Erupt`, `Volcano_End` | le volcan gronde, explose, se calme |
| `Meteor_Impact`, `Meteor_Break` | un météore tombe, puis casse |
| `Vault_Land`, `Vault_Break` | le coffre atterrit, puis s'ouvre |

## Zones suivantes et pièges

| Nom | Quand |
|---|---|
| `Hazard_Warn` | un danger du magasin va partir |
| `Trap_Door` | piège trappe |

## Par famille

- **Le coup de chaque arme** : `Weapons/<Id>_Hit`, un `Sound` par arme. Aucun n'est posé : toutes gardent `HitWindow_Impact` ou `HitWindowHeavy_Impact`. Ids :
  - Zones 1 à 6 : `Fists`, `Plunger`, `FryingPan`, `Wrench`, `Machete`, `TikiClub`, `StoneAxe`, `Crowbar`, `Shovel`, `CactusClub`, `Pickaxe`, `ShipOar`, `Hammer`, `Anchor`, `IcePick`, `Sledgehammer`, `FireAxe`, `ObsidianAxe`, `AngleGrinder`, `Chainsaw`, `MagmaHammer`.
  - Zones suivantes : `MochiMallet`, `GiantNigiri`, `GiantChopsticks`, `FishBone`, `CatPaw`, `RopeToy`, `SailAxe`, `BeardedAxe`, `BeerTankard`, `VikingShield`, `GoldKhopesh`, `MummyFist`, `JackalSceptre`, `MorningStar`, `SwordAndShield`, `BatteringRam`, `GoldTrident`, `LobsterClaw`, `Hammerhead`.
- **La musique de chaque événement**, dans `Assets/Music` : `MUS_Event_Cloverfall`, `MUS_Event_MoneyRain`, `MUS_Event_SpeedStorm`, `MUS_Event_Disco`, `MUS_Event_MeteorShower`. Sans elle, la musique de fond continue.

Certains moments n'arrivent que si leur interrupteur est allumé. Tes candidats du 25/12 sont dans [ta liste](2026-12-25_sons_manquants.md).

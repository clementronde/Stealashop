# Réserve : ce qui est codé mais pas en jeu (pour les prochaines mises à jour)

**Règle de Cantin (11/12)** : le DEV est le jeu définitif, exactement ce qui part en PROD. Tout ce que Cantin dit de ne
pas sortir maintenant est **éteint dans le DEV comme en PROD**, sans être effacé, et noté ici. Quand Cantin demande
« quoi faire pour la prochaine mise à jour », le chef code lui ressort cette liste.

**Rallumer une fonction** :
1. dans `src/shared/Config/Features.luau`, passer `X = true` (et `XDev = true` s'il existe) ;
2. retirer sa ligne « exclu » de `tools/ironix/profil-lancement.exceptions.tsv`, puis lancer `perl tools/ironix/profil-lancement.pl` ;
3. refaire ses tests (colonne « Tests ») ;
4. publier.

Le code, les modèles et l'UI sont toujours dans le jeu : rien n'est à refaire.

**Vue d'ensemble** :
- **Fonctions** : 9 ensembles, rangés par thème (section 1).
- **Outils de développement** : 2, éteints eux aussi (section 2).
- **Idées en attente** : 5, jamais codées (section 3).

À tenir à jour : ajouter une ligne dès que Cantin retire quelque chose, retirer la ligne quand c'est remis en jeu.

## 1. Fonctions codées, éteintes dans le DEV et la PROD

| Thème | Ce que le joueur ne voit plus | Interrupteurs | Retiré le, par | Ce qu'il manque avant de rallumer | Tests |
|---|---|---|---|---|---|
| Caisse exclusive | Caisse ×1/×3/×10 de la boutique Robux (6 objets exclusifs) | `RobuxCrate` | Cantin 11/12 | Créer les 3 produits (DEV et PROD) et leurs icônes, achat de test réel ; c'est un achat au hasard : questionnaire de maturité à revoir. **À faire en premier (Cantin, 11/12)** | T-255, T-300 |
| Défense de la boutique | Pièges, caméras et radar, vitre qu'on lance, marquage de qui frappe, grille, barre de PV de la vitre | `Traps`, `NewTraps`, `Cameras`, `CameraRadar`, `ShopGlassThrow`, `ShopDefenseMark`, `ShopLockGate`, `GlassHealthBar` | Cantin 10/12 (Clément 07/12 : défense plus tard) | Décider l'équilibre de la défense | T-570, T-571 et la liste de la défense |
| Verrou de la boutique | Bouton rouge, étiquette LOCK, invite E, tuile « Lock » de l'arbre | `ShopLock`, `ShopLockButton` | Cantin 11/12 | Rien de technique | T-648, banc l1112lock |
| Renaissance | Bouton, écran et avertissement de la renaissance, bonus permanent | `Rebirth`, `RebirthBT`, `RebirthKeepAll`, `RebirthCashWarning` | Cantin 10/12 | Décider la règle (seul l'argent perdu, L-545) | T-605, T-635 |
| Crochetage (test d'habileté) | Cercle à arrêter pendant l'ouverture d'un colis, luck gagnée, habillage de Clément | `Lockpick`, `LockpickOnOpen` (et `LockpickSkin`, allumé mais sans effet seul) | Cantin 10/12 | Rien de technique ; habillage livré (L-749) | T-672, T-718, T-719 |
| Potions | Potions au sol, onglet Potions, tuiles PotionLuck et PotionTime ; deux secteurs de la roue donnent 5 min d'argent à la place | `Potions` | Cantin 10/12 (Clément L-738) | Nouveaux lots de la roue (L-753) | T-701 |
| Boutique du bot | Boutique « Bot's Shop » et étapes du bot dans le tuto | `BotShop` | Cantin 10/12 | Rien de technique | T-700 |
| Cabine d'essayage | Cabine dans les boutiques et tuile de l'arbre | `FittingRoom` | Cantin 10/12 | Rien de technique | T-686 |
| « View all tiers » | Bouton et vue de tous les paliers de Speed dans la boutique Robux | `TrainingTierPicker` | Cantin 11/12 (« pas beau ») | UI de Clément (L-653) | T-618 |
| Vigiles de nuit | Vigiles et rondes de nuit. **Provisoire à la place** : à la tombée de la nuit, chacun rentre à sa boutique (`NightTeleportHome`, allumé : à éteindre quand ils reviennent) | `NightGuards`, `NightRoutes` | Cantin 11/12 (« en attendant de refaire les vigiles de nuit ») | Refaire les vigiles de nuit, points de ronde de Clément (L-679) | T-650 |

## 2. Outils de développement éteints (ne concernent pas les joueurs)

| Outil | Ce qu'il faisait | Interrupteur | Note |
|---|---|---|---|
| Prochain colis forcé | Commande d'admin `ForceNextUnbox` (vidéos) | `AdminForceUnbox` | Éteint avec la règle « DEV = PROD » ; à rallumer à la demande pour tourner une vidéo |
| Tuto sauté dans Studio | Pas de tuto au Play de Studio | `TutorialSkipInStudio` | Éteint : un Play de Studio a le tuto comme en PROD |

## 3. Idées et demandes en attente (pas encore codées)

- **Colis par zone** (L-758) : 20 modèles `BOX_Z<n>_<Rareté>` publiés par Clément ; le code se fait quand ils sont posés dans le DEV (Cantin, 11/12).
- **Rare Box de la roue** : même montée de zone que le fourgon, en plus lent ; V0 proposée le 07/12 : la laisser comme elle est.
- **Icônes des 9 badges** (L-763) : une par badge, par Clément, puis posées sur le Creator Hub.
- **Lots de la roue** (L-753) : deux nouveaux lots à la place des secteurs de potions.
- **Publication en un geste** : la PROD lit le profil et se nettoie seule au démarrage (proposé le 11/12).

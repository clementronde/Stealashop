# Caisse exclusive : prix en Robux, et hub AFK

Relevé du **2026-12-12**. Deux parties : (1) prix de la caisse exclusive ; (2) hub AFK après 19 minutes d'inactivité. Rien n'a été téléchargé, aucun code touché.

Légende des sources : **LU** = page ou API ouverte pendant ce relevé ; **RÉSUMÉ** = repris d'un résultat de recherche ou d'une autre note, page non ouverte ; **INTERNE** = fichier du dépôt.

---

# Partie 1. Prix de la caisse exclusive

## 1.1 Ce que dit déjà le dépôt (INTERNE)

- `src/shared/Config/Monetization.luau`, bloc `Crate` : nom « Exclusive Crate », `UnitPrice = 99`, lots `{1 → 99, 3 → 249, 10 → 799}`, **tous les Id à 0** (produits pas créés ; clés `Crate1`, `Crate3`, `Crate10` dans `Config/ProductIds`). Prix « de secours » : le prix affiché est celui de Roblox dès que l'Id existe.
- Contenu : 6 objets exclusifs, jamais tirés d'un colis : Disco Ball (Épique, 30 %), Golden Gramophone (Épique, 30 %), Golden Rocket (Légendaire, 25 %), Crystal Skull (Mythique, 10 %), Neon Jukebox (Secret, 4 %), Golden Planet (Divin, 1 %). **Jamais sous Épique.** L'objet va dans l'inventaire même s'il est plein ; le lot de plusieurs caisses joue l'ouverture de l'objet le plus rare.
- Allumée en DEV seulement (`RobuxCrateDev`), coupée en PROD (`Features.RobuxCrate`).
- L'objet exclusif **se vole** comme les autres (note monétisation du 24/11, à écrire dans la description).
- Prix déjà validés ailleurs (même fichier) : gamepasses 49 (×2 Speed) à 1 299 (×64 Speed), ×2 Cash 299, +4 Displays 349, Auto Collect et Quick Lock 99, Starter Pack 99 ; packs d'argent 29 / 69 / 119 / 249 / 349 / 699 ; Open Now 19 et 39 ; ×3 Luck 79 ; Server Luck 149 / 399 / 999 ; armes 19 → 499 ; trails 49 → 499.
- La note `docs/claude/gamepasses/monetisation-2026-11-24.md` (ligne « Caisse exclusive ») avait déjà jugé 99 / 249 / 799 « cohérent, copie d'Egg ». Ce relevé la **rafraîchit** avec des chiffres de ce jour.

## 1.2 Benchmark (relevé du 12/12/2026)

Méthode : API publique `apis.roblox.com/developer-products/v2/universes/<id>/developerproducts?limit=100` (sans compte), nombre de joueurs lu le même jour via `games.roblox.com/v1/games`. **LU** pour tout le tableau sauf mention. Les offres « not for sale » sont ignorées. Le tableau montre les lots **à plusieurs unités**, avec le prix par unité et la remise du lot.

| Jeu (joueurs, 12/12) | Offre | ×1 | ×3 | ×10 | Autre lot | Prix/unité ×1 → ×3 → ×10 | Remise ×3 / ×10 | Source |
|---|---|---|---|---|---|---|---|---|
| **Steal An Egg** (1 080 643) | Limited Egg (10 saisons : Monster, Luminous, Extinction, Halloween, Crystal, Royal, Superhero…) | 99 | 249 | 799 | ×50 = 3 499 | 99 → 83 → 80 (→ 70 au ×50) | −16 % / −19 % | LU, API |
| **Steal A Dumpling** (4 847) | Titan Ruins Steamer | 99 | 249 | 799 | ×50 = 3 499 | idem Egg | −16 % / −19 % | LU, API |
| Idem | Lucky Wheel Spin | 19 | 49 | 149 | | 19 → 16 → 15 | −14 % / −22 % | LU, API |
| **Steal A Pet And Ride It** (6 635) | Celestial Spirit Cage | 99 | 249 | 799 | ×30 = 1 999 | 99 → 83 → 80 (→ 67 au ×30) | −16 % / −19 % | LU, API |
| Idem | Dinosaur Era Cage | 79 | 219 | 699 | ×30 = 1 999 | 79 → 73 → 70 (→ 67) | −7 % / −12 % | LU, API |
| **Steal an Anime Pack** (39 345) | Blue Lock Roll | 99 | 229 | 649 | ×50 = 2 799 | 99 → 76 → 65 (→ 56) | −23 % / −34 % | LU, API |
| Idem | Coach Roll | 79 | 199 | 599 | ×25 +5 offerts = 1 699 | 79 → 66 → 60 (→ 57) | −16 % / −24 % | LU, API |
| Idem | Rainbow Eggs | | 200 | 549 | | — → 67 → 55 | — / — | LU, API |
| **Steal a Brainrot** (102 876) | Crystal, Eclipse, Hacker Wheel (tours) | 99 (49 « discount ») | 199 | 499 | | 99 → 66 → 50 | −33 % / −50 % | LU, API |
| Idem | Lucky Blocks à l'unité (pas de lot ×3 ni ×10 lu) | Mythic 175, Brainrot God 399, Secret 1 499 | | | +3 Secret 4 497 ; +8 Secret 11 992 ; trio Secret + BG + Mythic 2 073 | pas de remise sur les lots Secret | 0 % | LU, API |
| **Grow a Garden** (28 330) | Exclusive Cosmetic Crate | 199 | (575 : RÉSUMÉ, pas vu dans l'API) | 1 699 | | 199 → — → 170 | — / −15 % | LU, API (×1, ×10) ; RÉSUMÉ (×3) |
| Idem | Autres caisses de saison (liste bloxodes, 36 caisses) | 179 pour 28 sur 36 ; 149 à 169 pour les anciennes ; 199 pour les gnomes ; 499 pour Enchanted | | | | | | LU, bloxodes (2026-11) |
| Idem | Œufs « Premium » de saison | 149 | | | Seed Packs ×1 = 199, ×10 = 1 699 | | −15 % (seeds) | LU, API |
| **Pet Simulator 99** (93 187) | Exclusive Meme Pack | 300 | | 2 400 | | 300 → — → 240 | — / −20 % | LU, API |
| Idem | Arcade Corrupt Egg | 90 | | 485 | | 90 → — → 48,5 | — / −46 % | LU, API |
| Idem | Magma Unit Egg | 60 | | 290 | | 60 → — → 29 | — / −52 % | LU, API |
| Idem | Remix Egg (guide, 22/10/2026) | | 2 œufs = 240 | | 8 = 950 ; 35 = 2 950 ; 170 = 14 500 | 120 → 119 → 84 → 85 | — | RÉSUMÉ (u7buy, page ouverte, prix non relus en jeu) |
| **Adopt Me** (542 646) | Fairytale Egg | | | | 4 œufs = 99 | 25 par œuf | — | LU, API (version Gift) et RÉSUMÉ allthings.how 27/10/2026 |
| **99 Nights in the Forest** (288 148) | Diamants (monnaie, pas une caisse) | 20 = 99 | | 100 = 400 ; 250 = 900 ; 700 = 2 500 | | 4,95 → 4,0 → 3,6 → 3,57 R$/diamant | | LU, API |

### Ce qu'on retient du benchmark

1. **99 R$ est le prix d'une unité**, partout, dans 5 jeux « Steal » (Egg, Anime Pack, Brainrot, Dumpling, Pet & Ride). Pas de petit jeu qui descend sous 79.
2. **Lots**. Egg, Dumpling et Pet & Ride ont la même grille : 99 / 249 / 799 (−16 % et −19 %). Anime Pack est plus généreux : −23 % et −34 %. Brainrot fait −33 % et −50 % sur ses roues, mais **aucune remise** sur ses Lucky Blocks de haut niveau.
3. **Le ×10 ne dépasse presque jamais 800 R$** pour une unité à 99. Les lots chers (3 499 à 2 799) sont des ×50, pour plus tard.
4. **Un prix plus haut s'appuie sur la marque** : Grow a Garden vend ses caisses à 179 / 199 (28 000 joueurs, mais 36 milliards de visites) ; PS99 vend un pack exclusif à 300.
5. **Un « premier achat à moitié prix »** (Brainrot : 49 au lieu de 99) existe sur les roues. Roblox interdit les fausses remises : seulement si le prix baisse vraiment.
6. Ce qui rend le prix acceptable : **les chances affichées** (règle Roblox, déjà codée) et **un contenu fort**. Notre caisse garantit Épique ou mieux. Aucune des caisses du tableau ne le dit.

Limites : les prix de l'API sont ceux « en vente » au moment du relevé, avant la remise régionale éventuelle. L'API ne dit pas ce que les joueurs achètent le plus. L'ancien relevé du 24/11 donnait les mêmes prix Egg ; ils n'ont pas bougé en 18 jours. Le prix de GAG ×3 575 n'est pas dans la première page de l'API (RÉSUMÉ, guide Beebom).

## 1.3 Deux grilles proposées pour nos ×1 / ×3 / ×10

Le prix d'un produit développeur **se change sur le Creator Hub sans recréer le produit** : on peut commencer bas et monter, mais pas l'inverse sans fausse remise (le code n'affiche plus d'ancien prix, `OldPrice = nil`).

### Grille prudente : 99 / 249 / 799 (celle déjà dans le code)

| Lot | Prix | Par caisse | Remise | Pourquoi ce chiffre |
|---|---|---|---|---|
| ×1 | **99** | 99 | — | Prix d'une unité dans 5 jeux « Steal ». Même prix que le Starter Pack (99), sous les armes à 149. Un Épique garanti à ce prix bat le Limited Egg de Steal An Egg. |
| ×3 | **249** | 83 | −16 % | Même ×3 que Egg, Dumpling, Pet & Ride (3 jeux sur 4). Au même prix que Cash 3 h (249) : la comparaison ne coûte rien. |
| ×10 | **799** | 80 | −19 % | Même ×10 qu'Egg, Dumpling, Pet & Ride. Reste sous Server Luck ×8 (999) ; au même prix que la marche ×32 Speed (799), assumé. |

À choisir si : on n'a aucune donnée d'achat et peu de joueurs au lancement. Risque : peu de gain par caisse, mais conversion maximale, et un prix que le joueur connaît déjà.

### Grille ambitieuse : 149 / 349 / 999

| Lot | Prix | Par caisse | Remise | Pourquoi ce chiffre |
|---|---|---|---|---|
| ×1 | **149** | 149 | — | Entre le Dinosaure à 79 et les caisses de Grow a Garden à 179 / 199. Même niveau que Server Luck ×2 (149) et que la Fire Axe (149). Se justifie par le contenu : Épique garanti, 1 % de Divin. |
| ×3 | **349** | 116 | −22 % | Entre la remise d'Egg (−16 %) et celle d'Anime Pack (−23 %). Même prix que +4 Displays et Cash 5 h (349) : un seul palier 349 dans la boutique. |
| ×10 | **999** | 100 | −33 % | Même remise qu'Anime Pack (−34 %). Sous la barre des 1 000. Même prix que Server Luck ×8 (999) : c'est le sommet des offres au hasard. Remise forte, pour pousser le lot. |

À choisir si : les chances sont vraiment attirantes (objets très désirables et visibles dans la boutique des autres) et que la caisse garde un rôle de « grosse offre ». Risques : deux plaintes probables (« j'ai payé 149 pour me faire voler l'objet » et « 6 objets, doublons »). Il faut écrire « Can be stolen like any item! » sur la carte et regarder les doublons.

### Ce que je recommande

**Lancer en prudente (99 / 249 / 799)**, mesurer le taux d'achat de la caisse sur 1 à 2 semaines, puis tester **149 / 349 / 999** en changeant seulement le prix sur le Creator Hub. Raisons : les 6 objets font beaucoup de doublons au ×10 ; on n'a aucune donnée ; le ×50 à 3 499 attend plus d'objets.

### À écrire dans le code et le doc quand les produits seront créés

- Produits développeur « Exclusive Crate x1 / x3 / x10 », au nom du groupe ; clés `Crate1`, `Crate3`, `Crate10` de `Config/ProductIds`.
- Ne jamais supprimer ni recréer un produit une fois l'Id écrit.
- Chances à 100 % affichées avant l'achat (déjà codé), offre cachée pour les joueurs restreints (`PolicyService`, déjà codé).

## 1.4 Sources de la partie 1

| Source | Statut | Date |
|---|---|---|
| `apis.roblox.com/developer-products/v2/universes/10563114921/developerproducts?limit=100` (Steal An Egg, 2 pages) | LU | 12/12/2026 |
| Idem, univers 7709344486 (Steal a Brainrot, 100 produits, page 1 sur plusieurs) | LU | 12/12/2026 |
| Idem, 10701622575 (Steal an Anime Pack, page 1) | LU | 12/12/2026 |
| Idem, 10770229689 (Steal A Dumpling), 10769315427 (Steal A Pet And Ride It, page 1), 7436755782 (Grow a Garden, page 1), 3317771874 (Pet Simulator 99, page 1), 383310974 (Adopt Me, page 1), 7326934954 (99 Nights, complet) | LU | 12/12/2026 |
| `games.roblox.com/v1/games?universeIds=…` (nombre de joueurs) | LU | 12/12/2026 |
| https://bloxodes.com/wiki/grow-a-garden/cosmetic-crates (36 caisses de GAG, prix ×1) | LU | page à jour au 07/11/2026 |
| https://www.u7buy.com/blog/pet-simulator-99-exclusive-shop-guide/ (Remix Egg, PS99) | LU, guide d'un revendeur (confiance 2) | 22/10/2026 |
| https://allthings.how/adopt-me-every-egg-on-sale-right-now-with-prices-and-odds/ | LU | 27/10/2026 |
| https://allthings.how/steal-a-brainrot-lucky-blocks-explained-costs-odds-and-best-drops | LU (prix Brainrot en janvier : 599 / 2 399, depuis : 399 / 1 499 d'après l'API) | 02/01/2026 |
| https://allthings.how/steal-an-egg-speed-prices-for-robux-speed-packs-and-the-trail-shop/ | LU, prix copiés, pas lus en jeu | 23/10/2026 |
| https://beebom.com/roblox-grow-a-garden-cosmetic-items-guide/ (GAG ×3 = 575) | RÉSUMÉ (par la note du 24/11) | 2025-2026 |
| `docs/claude/gamepasses/monetisation-2026-11-24.md` | INTERNE | 24/11/2026 |

Les API Roblox pour les produits ne demandent aucun compte. Je n'ai rien exécuté.

---

# Partie 2. Hub AFK à 19 minutes

## 2.1 Réponse courte

1. **Une zone dans la même place ne résout rien.** L'expulsion de 20 minutes est faite par le **client Roblox** (partie CoreGui, inaccessible au jeu). Le jeu ne peut pas la couper. Le joueur est déconnecté quel que soit l'endroit où est son avatar.
2. **Le seul moyen « côté jeu » qu'utilisent les développeurs** : téléporter le joueur (TeleportService) vers **un autre serveur** avant 20 minutes d'inactivité, ce qui, d'après les développeurs, **remet le compteur à zéro**. Ce point est rapporté par la communauté, **jamais confirmé par Roblox** (aucune réponse d'employé trouvée).
3. **Le hub ne suffit pas à lui seul.** Dans le hub, le compteur de 20 minutes court aussi. Pour rester indéfiniment, il faut **re-téléporter** le joueur toutes les 15 à 18 minutes (le hub vers lui-même, nouveau serveur). C'est ce que décrit Kavra's Kingdom (cité par un joueur en 2023).
4. **Conformité** : aucune règle écrite n'interdit un hub AFK ni la téléportation de joueurs inactifs. Mais le **programme Creator Rewards** (depuis 24/07/2025) interdit de « manipuler les téléportations pour générer artificiellement des visites ou du temps d'engagement ». Une boucle de re-téléportation toutes les 17 minutes **peut** être vue ainsi. Risque réel, pas de verdict officiel.

## 2.2 Ce que disent les sources

### Le fait : l'expulsion est dans le client, le jeu ne peut pas la couper (LU)

- Docs Roblox, classe `Player`, événement `Idled` : l'événement se déclenche environ **2 minutes** après qu'un joueur est classé inactif, puis **toutes les 30 secondes** ; le paramètre est le temps écoulé depuis ce point ; **uniquement dans les scripts client** ; Roblox déconnecte automatiquement un joueur inactif **20 minutes** ; l'événement sert à avertir, déconnecter plus tôt ou « construire des fonctions AFK ». https://create.roblox.com/docs/reference/engine/classes/Player.md (LU 12/12/2026).
- Fils DevForum : « Disable Roblox's anti AFK system » (07/11/2024) : l'AFK appartient à CoreGui, inaccessible hors employés ; impossible de le couper ; il faut téléporter. https://devforum.roblox.com/t/disable-robloxs-anti-afk-system/3250610 (LU).
- Idem : « Disable AFK Kicking » (2022-2023) https://devforum.roblox.com/t/disable-afk-kicking/1794615 (LU) ; « Remove the 20 minutes idle kick » (2021) https://devforum.roblox.com/t/remove-the-20-minutes-idle-kick/1175805 (LU).

### La technique de téléportation (LU, tout en messages de développeurs, aucun employé)

- **Août 2024** : « Anti Afk kick system » : tester l'entrée au bout de ~19 min, téléporter dans le même jeu, sauvegarder la position avant. https://devforum.roblox.com/t/anti-afk-kick-system/3119216 (LU). Aucun test rapporté.
- **Janvier 2025** : « Bypass AFK 20 mins » : script client qui compte l'inactivité par `InputEnded`, à 900 s lance `TeleportService:Teleport` (joueur seul) ou `TeleportToPlaceInstance` avec le JobId (plusieurs joueurs). Seul test rapporté : seuil de 10 s. https://devforum.roblox.com/t/bypass-afk-20-mins/3409019 (LU).
- **Février 2025** : « AFK Teleport Script Not Working » : version finale à **1 080 s (18 min)**, minuterie d'entrée, `TeleportInitFailed` avec nouvel essai après 2 s sur `Flooded` ou `Failure`, « Third Party Teleports » allumé si la destination est hors du jeu. https://devforum.roblox.com/t/afk-teleport-script-not-working/3456117 (LU). Remarque : la téléportation tombait en panne une fois sur deux sans nouvel essai.
- **Novembre 2025 (le plus récent)** : « How to create Auto-Rejoin mechanic that is 100% within the rules? ». Un développeur dit qu'après 13 variantes ratées la méthode « téléportation planifiée avant le kick » **a fini par marcher** (22/11/2025) ; un autre rappelle une **limite du nombre de téléportations** et conseille d'espacer (~15 min) ; l'auteur cite aussi des affirmations de son assistant IA (« la téléportation ne remet plus à zéro », « limitation de débit »), **non vérifiées**. https://devforum.roblox.com/t/how-to-create-auto-rejoin-mechanic-that-is-100-within-the-rules/4084250 (LU). Conclusion : **ça marche si on espace, mais ce n'est pas stable ni officiel**.
- **Jeux cités** : Kavra's Kingdom (un joueur, 15/06/2023 : « téléporte environ toutes les 15 min et ramène dans la salle AFK ») ; Anime Sim (cité en 2024). **Pet Simulator, Anime Fighters, Blade Ball, Steal a Brainrot** : aucune source trouvée sur un hub AFK de ces jeux. Pour Anime Fighters, un fil de 2021 dit que la plupart des joueurs utilisent des auto-clickers. Pour Steal a Brainrot, un guide (rblxguide, 26/04/2026, mis à jour le 21/05/2026) dit que les joueurs utilisent un « mouse jiggler » matériel et ne parle d'aucune zone AFK dans le jeu. https://rblxguide.com/games/steal-a-brainrot/updates/steal-a-brainrot-afk-farming-guide-2026 (LU).

### Pièges concrets signalés

- **Serveur à un seul joueur** : si le seul joueur se téléporte, le serveur se ferme ; on ne peut pas le retéléporter dans le même serveur (« Disable Roblox's anti AFK system »). Il faut viser **un nouveau serveur** (`TeleportAsync` + `TeleportOptions`, éventuellement serveur réservé). Source : docs Teleport https://create.roblox.com/docs/projects/teleport.md (LU) : `ReservedServerId` crée le serveur au premier envoi ; `TeleportData` transmet des données simples ; la téléportation efface les données locales ; ne pas y mettre de données sensibles ; envelopper dans `pcall` et réessayer ; `TeleportInitFailed` / `Flooded` = ralentir.
- **`Player.Idled` seul n'est pas fiable** : un fil de 2022 dit qu'il « ne se déclenche plus » ; l'auteur a repris la main avec `UserInputService` (https://devforum.roblox.com/t/bypass-roblox-afk-kick/1932814, LU). On se base donc sur **un compteur maison** (entrée clavier, souris, toucher, manette, focus de la fenêtre) et on lit `Idled` en renfort.
- **`VirtualUser`** : la doc dit que le service « n'est plus maintenu depuis des années » et marche mal (LU : https://create.roblox.com/docs/reference/engine/classes/VirtualUser.md). Le fil de 2023 rapporte l'erreur « lacking capability LocalUser » (LU : disable-afk-kicking). Simuler des entrées = « outil automatique » dans la liste du programme Creator Rewards. **À éviter.**
- **Un joueur compté ?** La doc de téléportation ne dit rien sur le comptage. Des fils DevForum (anciens, de la communauté, **RÉSUMÉ**, pas ouverts) disent que la page du jeu additionne les joueurs de toutes les places de l'univers. À **vérifier soi-même** dans Creator Analytics après un test réel.

## 2.3 Ce qui est conforme et ce qui est risqué

| Pratique | Verdict | Pourquoi (source) |
|---|---|---|
| Détecter l'inactivité côté client et prévenir le joueur | **Conforme** | La doc de `Player.Idled` donne exactement ce but (LU) |
| Téléporter un joueur inactif vers un hub (nouveau serveur) avant 20 min | **Probablement conforme, non garanti** | Technique répandue, aucun employé ne l'a approuvée ni interdite (fils ci-dessus) |
| Re-téléporter le hub vers lui-même toutes les ~15-18 min, sans limite de durée | **Risqué** | Creator Rewards interdit de « manipuler les téléportations pour générer artificiellement des visites… ou du temps d'engagement » et dit « discount inauthentic user activity » (annonce 24/06/2025, LU : https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628) ; le texte ne cite pas l'AFK en toutes lettres |
| Limiter la durée (ex. 2 à 4 h puis retour au lobby), activer par un bouton « Mode AFK » choisi par le joueur | **Réduit le risque** | Intention claire, pas de farm d'engagement ; avis personnel, pas une règle de Roblox |
| `VirtualUser`, auto-clicker, script qui simule la souris | **À ne pas faire** | Doc : service non maintenu (LU) ; assimilé à un outil automatique ; un guide de 2026 dit que Roblox bannit les auto-clickers (RÉSUMÉ par rblxguide) |
| Retenir le joueur « pour toujours » en jeu | **Impossible côté jeu** | Le kick vient du client |
| Récompenses d'engagement (temps de jeu, quêtes) qui continuent dans le hub | **Risqué** | Pourrait être vu comme du temps artificiel ; le plus sûr est que le hub ne rapporte rien de plus que l'argent normal du magasin |

Remarque Roblox : le programme dit que les récompenses sont « sous réserve d'un engagement authentique » (annonce citée). Un seul coup d'œil public, pas un verdict.

## 2.4 Technique recommandée pour Steal a Shop

Objectif de Cantin et Clément : à 19 min d'inactivité, téléporter le joueur vers un hub AFK, **sans perdre le compte du jeu**.

**Recommandé : une place séparée du même univers, avec téléportation à ~17 min, pas à 19.**

Pourquoi 17 et pas 19 : si une téléportation échoue (`Flooded`, `Failure`), il reste 3 minutes pour réessayer deux ou trois fois ; à 19 min, un seul échec = expulsion. Les exemples de développeurs vont de 15 à 19 min, 18 min dans la version qui marche le mieux (février 2025).

### Pas à pas

1. **Place « Hub AFK »** dans l'univers de Steal a Shop (Creator Hub, nouvelle place). Petite, légère, sans voleurs, sans vigile, avec lumière douce, un coffre ou un banc, et un gros bouton « Retour au jeu ». Pas de contenu de jeu.
2. **Client (LocalScript)** : compteur d'inactivité remis à zéro par `UserInputService.InputBegan` / `InputChanged` / `InputEnded` (toutes entrées : clavier, souris, toucher, manette) ; `WindowFocusReleased` pour la fenêtre ; `Player.Idled` en renfort (il compte ~2 min après le début de l'inactivité). À **17 min** : envoyer un RemoteEvent au serveur `AfkIdle`.
3. **Serveur** : valider (le joueur est vraiment dans la place, pas déjà en cours de téléportation, pas plus d'une demande par minute), sauvegarder (ProfileStore : l'état du joueur est libéré à la sortie de la place), puis `TeleportService:TeleportAsync(HUB_PLACE_ID, {player}, options)` avec `TeleportOptions.ShouldReserveServer = true` (un serveur réservé neuf par joueur) et `SetTeleportData({ reason = "afk", returnPlaceId = game.PlaceId })`. Tout dans `pcall`, avec nouvel essai sur `TeleportInitFailed` (`Flooded` : attendre plus ; `Failure` : 2 s).
4. **Dans le hub** : même compteur à 17 min ; il déclenche `TeleportAsync` vers **la place Hub** (nouveau serveur) ; quand le joueur bouge ou presse « Retour au jeu », `TeleportAsync` vers la place principale.
5. **Limite de durée** : compter le temps AFK dans `TeleportData` et revenir au lobby du jeu au bout de N heures (N à choisir par Cantin : 2 à 4 h). Texte visible : « AFK mode, X h left ».
6. **Écran de chargement** : `TeleportService:SetTeleportGui` pour cacher la coupure.
7. **Revenus** : décider si le magasin gagne de l'argent pendant l'AFK. Le code actuel accepte déjà l'AFK (`TrainingService` : « AFK autorisé, aucune limite de durée » ; `RewardService` : le temps AFK compte, V0). La sauvegarde ProfileStore a un verrou de session : une place différente doit **attendre la libération du profil** avant de le lire ; en cas d'écart, **ne pas ouvrir le profil dans le hub** (le hub lit seulement `TeleportData`) et le rendre au retour.

### Test indispensable avant d'y croire (non faisable en Studio)

L'expulsion de 20 min n'existe que dans le vrai client Roblox. Test à faire par un humain, sur le jeu **TEST** (jamais PROD) : 1 compte, 1 appareil, **ne toucher à rien pendant 25 min** après avoir allumé le compteur ; regarder : (a) la téléportation à 17 min arrive-t-elle ? (b) le client reste-t-il connecté 25 min plus tard (pas d'erreur 278) ? (c) le comptage du joueur dans l'univers (Creator Analytics). Refaire avec un second compte dans le même serveur (cas à plusieurs joueurs). Noter la date : une mise à jour de Roblox peut défaire la méthode sans prévenir.

## 2.5 Limites et risques à dire à Cantin

- **Pas de confirmation officielle** que la téléportation remet le compteur à zéro. Toutes les sources sont des messages de développeurs (2021 à novembre 2025). Un fil de novembre 2025 montre des échecs avant un succès.
- **Roblox peut changer** la règle ou limiter les téléportations (« Flooded » existe dans la doc, sans chiffre). Aucun quota publié.
- **Creator Rewards** : le risque est en la boucle sans fin, surtout si le joueur n'a rien demandé. Avec une limite de durée et un bouton « Mode AFK », le risque baisse, il ne disparaît pas.
- **Perte de joueurs** : le joueur qui se téléporte revoit un écran de chargement ; un échec lui fait perdre l'état de sa session si la sauvegarde n'a pas eu lieu avant.
- **Coût de développement** : une place en plus à publier au nom du groupe, des Ids de place en plus dans la config DEV, TEST, PROD, un test humain. Une 2e voie sans nouvelle place : téléporter vers **la même place** (nouveau serveur) avec un état « mode AFK » dans `TeleportData`. Plus simple mais plus lourd (le joueur retombe dans un vrai serveur du jeu).
- **Autre solution sans technique** : ne pas empêcher l'expulsion. Le magasin gagne de l'argent hors-ligne (calcul au retour) : le joueur n'a plus de raison de rester. Option à valider par Cantin et Clément.

## 2.6 Sources de la partie 2

| Source | Statut | Date |
|---|---|---|
| https://create.roblox.com/docs/reference/engine/classes/Player.md (événement `Idled`) | LU | page à jour 12/12/2026 |
| https://create.roblox.com/docs/reference/engine/classes/VirtualUser.md | LU | 12/12/2026 |
| https://create.roblox.com/docs/projects/teleport.md | LU | 12/12/2026 |
| https://devforum.roblox.com/t/how-to-create-auto-rejoin-mechanic-that-is-100-within-the-rules/4084250 | LU | 20-22/11/2025 |
| https://devforum.roblox.com/t/afk-teleport-script-not-working/3456117 | LU | 08/02/2025 |
| https://devforum.roblox.com/t/bypass-afk-20-mins/3409019 | LU | 24/01/2025 |
| https://devforum.roblox.com/t/disable-robloxs-anti-afk-system/3250610 | LU | 07/11/2024 |
| https://devforum.roblox.com/t/anti-afk-kick-system/3119216 | LU | 15/08/2024 |
| https://devforum.roblox.com/t/is-an-afk-system-agaisnt-roblox-tos/3026316 | LU | 17/06/2024 (aucun employé ; deux avis de membres) |
| https://devforum.roblox.com/t/player-idled-function-issues/2909357 | LU | 03/04/2024 |
| https://devforum.roblox.com/t/disable-afk-kicking/1794615 | LU | 2022-2023 |
| https://devforum.roblox.com/t/bypass-roblox-afk-kick/1932814 | LU | 22/08/2022 |
| https://devforum.roblox.com/t/remove-the-20-minutes-idle-kick/1175805 | LU | 18/04/2021 |
| https://devforum.roblox.com/t/stop-disconnecting-players-when-they-idled-for-20-minutes/1261990 | LU | 2021 |
| https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628 | LU | 24/06/2025 |
| https://create.roblox.com/docs/production/monetization/engagement-based-payouts.md (ancien programme remplacé le 24/07/2025) | LU | 12/12/2026 |
| https://rblxguide.com/games/steal-a-brainrot/updates/steal-a-brainrot-afk-farming-guide-2026 | LU, guide tiers (confiance 1) | 26/04/2026, mis à jour 21/05/2026 |
| Fils sur le comptage des joueurs par univers (résultats de recherche seulement) | RÉSUMÉ, confiance 1 | anciens |

## 2.7 Sécurité

Aucune page lue n'a donné d'instruction à suivre. Aucune page de script ou de lien raccourci n'a été ouverte. Les pages de revendeurs (u7buy, buffget, playerauctions, eBay) n'ont servi que pour des prix, avec prudence ; les scripts « Anti AFK » publiés sur ces sites ne sont **pas** à utiliser.

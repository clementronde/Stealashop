# Coups corps entier, joie sur la casse, coup en zone safe sur place (Cantin 22/12, lot I, L-988 et L-986)

Base `a51521b2`, rien poussé. Statut : Codé, Vérifié auto. Pas joué : aucune des nouvelles animations n'est encore posée en DEV.
Interrupteurs : `FullBodyHits` et `SafeHitInPlace` (`X` et `XDev` à `true`). Coupés, ou sans les objets de Clément : comme avant,
sauf la poussée de zone safe, supprimée dès que `SafeHitInPlace` est allumé.

## Fait

**L-988**
- À l'arrêt, poings et ventouse jouent les coups `*_Full` ; en mouvement, le haut du corps. Joueur qui part pendant un coup :
  la version haut du corps prend la suite au même instant ; un seul coup compté, un seul son.
- `*_Finish` part quand le coup devrait casser. La joie ne se joue que si le serveur confirme que c'est bien lui qui a cassé.
  Sinon le geste s'arrête à `CheerStart`. Un coup normal qui casse quand même enchaîne sur la joie seule.
- Jamais un coup en plus : les clics pendant `*_Finish` ne lancent rien. Marcher, être attrapé ou un refus arrête la joie.
- `WindowBroken` porte maintenant le casseur (3e argument, facultatif).
- Porte d'un joueur : comprise. Clics à chaque image : testés (aucun bot de frappe trouvé dans `src`).
- Présentoir : aucun n'est cassable dans le code. Cibles d'événement (camion) : pas de `WindowBroken`, donc pas de joie.
- `CarryRun` : vitesse de lecture plafonnée à 2 au lieu de 3.

**L-986**
- Serveur : en zone safe, plus aucune vitesse donnée à la cible ; il envoie le côté touché (`BatPushSide`).
- Client : une des quatre animations `Pushed*` selon le côté et les mains, effet, son, arrêt de 0,04 s. Le frappeur voit et
  entend son coup dès l'impact, sans doublon à la confirmation. Couloir et défense de sa boutique inchangés.

## Preuves

- Banc neuf `tools/ironix/bancs/coups2212-banc` : 201 vérifications, 0 échec (réseau 50 et 150 ms, coupé, objets absents,
  7 mutants rouges).
- `pvp2112-banc` adapté (passe « place », 2 mutants de plus) : 176, 0 échec.
- `refusedhit`, `a519`, `a503`, `vitrecoups` verts sur le code final ; `batrewind` vert un commit plus tôt (`5189d4bc`), pas relancé.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- **Deux voisins rouges** :
  - `a538`, rouge à cause de ce lot : il attend 36 `Hit_*` au contrat, il y en a 43 (7 ajoutés exprès). Seul échec sur 131. Le
    nombre est dans `a584-bancs/a538.pl` (notes, hors dépôt), non modifié : y remplacer 36 par 43.
  - `a09`, déjà rouge sur la base, même contrôle : une entrée de son par marqueur (44 pour 46 avant, 51 pour 57 maintenant). Les 4
    `Pushed*` creusent l'écart : leur son est joué par `BatController`.
- Pas lancé : `fideliteb1-banc`, qui utilise `FreezePlayer`, touché ici (limite de 8 voisins atteinte). À passer à la fusion.
- Le banc simule les pistes d'animation : il prouve les règles, pas le rendu.

## Pour le chef, à la fusion

- Fichiers d'autres lots : `WindowService` (F), une ligne, `FireAll(window.Id, impactPoint, breaker)` ; `Net/Definitions` (G),
  l'argument `breaker` de `WindowBroken`. Sans la ligne de F, plus de joie.
- Lanceur : `"coups2212:$REPO/tools/ironix/bancs/coups2212-banc/run.sh:$REPO"`.
- `Hit_Fists_Kick` ne sort plus aux poings à l'arrêt : la note de Clément ne donne que Jab et Hook en corps entier.

## V0 (à dire à Cantin)

| Valeur | Raison |
| --- | --- |
| Remplaçants en mouvement de `Finish` : `Hit_Fists_Jab`, `Hit_Plunger_Stick` | la note n'en donne pas |
| Fondu de 0,05 s entre corps entier et haut du corps | court, sans saut visible |
| 1 s au plus d'attente du serveur, 2 s au plus de blocage, coup gardé 2 s | sécurités réseau |
| Avance du frappeur seulement si le coup est sûr (pas tapis, tuto, porteur, ni ma boutique) | pas d'effet pour un coup refusé |
| Placement de l'effet : `HeadGap` 0,12, `HeadLift` 0,1, `SwingLead` 2 | à juger en jeu |

## À poser par Clément

Dans `ReplicatedStorage/Assets/Animations/Player`, **en même temps que ce code**.

ID à remplacer (ne pas supprimer ni renommer l'objet) :

| Objet | ID |
| --- | --- |
| `Hit_Fists_Jab` | 106577483044888 |
| `Hit_Fists_Hook` | 124712079239524 |
| `Hit_Plunger_Stick` | 82394482798950 |
| `Hit_Plunger_Jab` | 104264853981572 |
| `Hit_Plunger_Swat` | 76905776866840 |
| `CarryRun` | 89281626380675 |

Objets `Animation` à créer :

| Objet | ID |
| --- | --- |
| `Hit_Fists_Jab_Full` | 76093246306843 |
| `Hit_Fists_Hook_Full` | 93720795275655 |
| `Hit_Plunger_Stick_Full` | 94029129973926 |
| `Hit_Plunger_Jab_Full` | 139079559766631 |
| `Hit_Plunger_Swat_Full` | 125475459538604 |
| `Hit_Fists_Finish` | 72764610559656 |
| `Hit_Plunger_Finish` | 93760952008348 |
| `Pushed` | 80695131973386 |
| `Pushed_Hands` | 95208343713316 |
| `Pushed_Hands_Mirror` | 79873558049526 |
| `Pushed_Mirror` | 95377731532065 |

Ailleurs :
- `Assets/FX/FX_PlayerHit` : Model, attributs `Arret` 0.04 et `Duration` 0.4 ; `Root` ancrée avec `Lumiere`, `Grains_Droite`,
  `Grains_Gauche`, `Fumee_Droite`, `Fumee_Gauche` ; émetteurs avec `EmitCount`. Textures `FX_Air_Doux` 73997285799133, `FX_Grain`
  75281270834588.
- `Assets/Sounds/Batte_Coup` : 75976280585380.
- 4 vendeurs du hub, `Animations/Idle` : `Vendor_Idle` 129018575520006 (aucun code).

## À savoir, sans compensation de notre part

- La joie démarre environ 0,69 s après le clic, ralenti de 0,20 s compris. Aucun son ni effet n'est livré pour `Cheer`.
- Si la vitre se régénère juste avant le dernier coup, `*_Finish` ne casse pas et le joueur perd environ 0,69 s de frappe.
- Les poings sont un `Tool` : la cible poings nus joue donc `Pushed_Hands`. Règle suivie telle quelle ; Clément confirme ?
- À pleine vitesse, le plafond de 2 désaccorde un peu `CarryRun` des jambes.
- Le relais entre deux animations garde l'ancienne à un poids de 0,01 pour que son marqueur parte encore ; Roblox devrait le
  faire, à voir en jeu (sinon le coup part au délai de secours de 0,3 s).
- Ventouse molle (`Splat`, `FX_VentouseAir`) : attend son modèle, rien de codé. `Hit_Plunger_FinishStick` et `CarryIdle` : choix
  de Clément en attente.

## Avis : glisser le joueur à la bonne distance (non codé)

Oui, mais petit : seulement à l'arrêt, seulement si l'écart est de 1 stud au plus, en 0,10 s avant l'impact, et jamais en
mouvement ni pour une porte. Les distances de la note vont de 2,4 à 5,3 studs : corriger tout l'écart déplacerait le
joueur sans qu'il le demande et gênerait la fuite. À essayer d'abord au LAB, décision à Cantin.

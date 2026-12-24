# Décor de DISCO et de METEOR SHOWER sur la map (L-1023, 24/12)

Base 32ba0b03. Statut : **Codé · Vérifié auto (serveur, calculs, lumière, modules client joués du démarrage à la fin sur le faux Roblox) · jamais vu dans Studio · Validé T- : sans objet pour l'instant · pas en PROD**.

## Ce qui est fait

Tant que les modèles de Clément ne sont pas dans `ReplicatedStorage/Assets/FX/Evenements`, ou interrupteurs coupés, rien ne change (banc : scénarios `absent` et `off`). Dès qu'ils y sont, au DEV :

- **Serveur** (`EventActionsService`) : publie `ReplicatedStorage/EventScene` (type, heure de début, graine, milieu de la rue de chaque zone, heure d'ouverture de la boule, roches en vol). Pose le volcan à son attribut `Place`, `Persistent`, sans collision. Vagues, nombre de caisses, droits, raretés : inchangés.
- **Client** (`EventDecorController`, `EventDecor/DiscoScene`, `EventDecor/VolcanoScene`) : dessine la soirée disco autour de la boule de la rue du joueur, et l'éruption (lave, colonne, gouttes, fumées, roches en arc avec traînée et ombre, météore qui se fend puis s'ouvre).
- **Calculs communs** (`Shared/EventDecor`) : valeurs et courbes reprises des deux scripts du 24/12.
- **Lumière** : `SkyController.SetEvening(force)` ; il reste seul à écrire Brightness, Ambient, OutdoorAmbient, ExposureCompensation, EnvironmentDiffuseScale.
- **Teinte qui défile** (Color1 à Color3 de `FX_Event_Disco`) : coupée partout dans `EventThemeController`, décor ou non, sans interrupteur (oui de Cantin, 24/12). Quand le décor est publié, la lumière du thème prend en plus les valeurs du script (soir disco, ciel « neuf » du volcan).
- **Ancien code** : la boule et le météore d'avant ne prennent plus un modèle rangé dans `Assets/FX/Evenements` ; interrupteurs coupés, ce sont les formes provisoires du code, comme aujourd'hui.
- **Interrupteurs** (`X = false`, `XDev = true`) : `EventDiscoReflections`, `EventDiscoReflectionsPhone`, `EventVolcano`, `EventMeteorDrops`. `AdminAbuseThemes` non touché. Réserve mise à jour.

## V0 prises (à confirmer)

1. **Teinte qui défile** : tranché, coupée partout (elle disparaît donc aussi en PROD à la prochaine publication ; `CcTint` et le reste du thème ne changent pas).
2. **Soirée et nuit** : la soirée s'applique sur le ciel du moment, multipliée par la part de jour. De nuit : la nuit seule, ni exposition ni lumière diffuse touchées. Fondu d'entrée et de sortie de 2 s (son script n'en a pas : image fixe). Remise exacte à force 0 ; la mort ne change rien (rien n'est attaché au personnage) ; au départ du joueur il n'y a rien à remettre.
3. **« Dans la zone où se trouve le joueur » : oui, le tirage de la rue change quand le décor joue.** DISCO : la caisse de chacun tombe de la boule de la rue où il se tenait au début de la vague (rue la plus proche s'il est au lobby ; rue pleine ou fermée : la rue tirée, comme avant). METEOR SHOWER (`EventMeteorDrops`) : les météores tombent dans les rues où se tiennent des joueurs, chacune son tour, sinon dans la rue tirée. Nombre de caisses et droits inchangés. Messages neufs sans numéro de zone (`Config.Decor.Messages`).
4. **VISUAL EFFECTS OFF** : la boule (elle tourne et s'ouvre), le ciel, le volcan, sa lave et ses roches restent ; sans taches, rayons, lampes, façades, projecteurs, fumée ni lampes de caisse. **Téléphone** : ses réglages téléphone (60 éclats, 0 lampe de plus, façades à 150 studs, 20 nappes, 12 gouttes, fumée à moitié). Téléphone avec `EventDiscoReflectionsPhone` coupé : boule et ciel seuls.
5. **Volcan** : posé par le serveur à `Place`, le temps de l'événement. Roches : 3 à 5 s de vol selon la distance (400 studs/s), jamais dans un magasin ni en zone safe (`FindSpotIn`), à 12 studs au moins de tout joueur au tirage, fin de vol (90 studs) sans obstacle visible, 25 studs entre deux chutes. Aucun dégât, aucune collision.
6. **Météore** : fendu à 2/3 des coups restants, prêt à 1/3, ouvert quand il est cassé ; il reste ouvert 40 s (durée de ses caisses).
7. **Boule** : s'ouvre 2 s après le début de la vague (1 s, 44 degrés), caisses à 3 s comme avant, ouverte 2 s, refermée en 1 s. Elle suit le joueur dans une autre rue après 2 s passées là-bas (elle est reconstruite, façades recalculées par tranches de 1,5 ms).

## Écarts avec les scripts de Clément (signalés, pas compensés)

- **Tremblement du cratère** : aucune valeur dans son script, pas codé.
- **Ses six roches de décor en vol** : pas reprises ; seules les roches à casser volent (1 à 3 par vague). Une « pluie » plus dense demande une décision : des roches qui tombent sans caisse tromperaient le joueur.
- **Caisse dans la roche** : son image montre une caisse géante (×3,2) au cœur de la roche ; en jeu ce sont les vraies caisses, une par joueur qui a assez frappé, à leur taille, qui partent du centre de la roche ouverte. Pareil pour la boule.
- **Gouttes** : son tirage est fait sur une image fixe ; ici chaque goutte a son propre tirage, pour être la même à chaque image et chez chaque client.
- **Sol des taches** : hauteur du sol au milieu de la rue (relevée par le serveur), pas la hauteur la plus fréquente autour du joueur.
- **Axe de la rue** : supposé le long de X comme dans ses scripts (rangées de façades tous les 75 studs depuis x = 30, arc des roches écarté en Z). Zones 7 à 12 : pas vérifié.
- **Émissif du soir de la boule** et teinte de la roche du volcan : ceux du modèle livré, le code n'écrit pas de couleur.
- **Lumière du thème** : ses valeurs sont posées par écarts sur le ColorCorrection du jeu (méthode d'`EventThemeController`), pas sur un effet neuf comme son script ; identique si celui du jeu est neutre. La pluie de particules et la musique du thème d'avant restent.
- **Réserve de taches de façade** : 240 (son réglage « en marche »), 80 sur téléphone.

## Ce qui reste à Clément

Dans `ReplicatedStorage/Assets/FX/Evenements`, sans script :

| Nom | Ce que le code lit |
| --- | --- |
| `ENV_Event_DiscoBall` (Model) | pièces `Coque_D`, `Coque_G`, `Calotte`, `Ceinture` (×2, nom commençant par « Ceinture ») qui tournent ; le reste fixe. Attributs `Charniere_D`, `Charniere_G` : Vector3 **dans le repère du pivot** (repli : -9 / 9, 73.4, 0). Le centre de la boule est pris au milieu des deux coques |
| `SKY_Event_Disco`, `SKY_Event_Volcano` (Sky) | clonés dans Lighting, le ciel du jeu est rangé puis remis |
| `ENV_Event_Volcano` (Model) | attribut `Place` (**CFrame**) ; `SurfaceAppearance` sous `Volcan_Roche` et `Volcan_Lave` (émissif animé) ; émetteurs `FX_FumeeVolcan_Panache`, `FX_FumeeVolcan_Base` livrés éteints |
| `ENV_Event_Meteor` (Model) | pièce `Coeur` (cachée à l'ouverture) ; sur chaque éclat, attributs `fendu`, `pret`, `eclats` (**CFrame, pivot × attribut**) ; pivot en bas au centre |
| `Pieces` (dossier) | 3 MeshPart, triés par nom (le 2e sert d'ombre et de cœur de magma) |
| `Matieres` (dossier) | `SurfaceAppearance` dont le nom contient « vif » et « moyen » |
| attributs du dossier | `Tex_nappe_pres`, `Tex_nappe_loin`, `Tex_eclat`, `Tex_rayon`, `Tex_coulee`, `Tex_jet_corps`, `Tex_jet_langues`, `Tex_traine` (texte) |

À confirmer par lui : le repère des charnières, les noms dans `Pieces` et `Matieres`, la `Place` du volcan dans le DEV.

## Vérifié automatiquement

Banc `discovolcan` (`tools/ironix/bancs/discovolcan-banc`), vrais modules, attentes calculées à part d'après ses scripts :

- mouvement : rotation à 6 s et 100 s, ouverture à 8 instants, coques sur leurs charnières, 100 et 60 éclats, arc de quatre roches de son film, taille des roches, cratère, coulées, parabole d'une nappe ;
- lumière : soir de jour, mi-fondu, remise à l'identique (cycle coupé et en marche), nuit jamais assombrie deux fois, retour à l'aube ;
- teinte coupée et lumière du script quand le décor joue, attributs d'avant sinon ;
- DISCO : scène publiée, plus de boule serveur, caisse de chacun dans sa rue, droits inchangés ;
- METEOR SHOWER : volcan à sa place, Persistent, sans collision ; chutes dans la rue, hors zone safe, loin des joueurs, 3 à 5 s de vol ; frappable seulement posé ; cassé = ouvert, une caisse pour qui a assez frappé ;
- modèles absents et interrupteurs coupés : boule, message et tirage d'avant ;
- client, vrais `EventDecorController`, `DiscoScene`, `VolcanoScene`, `SkyController` (faux Roblox complété dans `client.luau` : Lighting, BulkMoveTo, fromMatrix, WorldCFrame en écriture, AddToFilter) : modèles absents = démarrage sans erreur, rien de créé ; un DISCO puis un METEOR SHOWER entiers sur PC, téléphone, VISUAL EFFECTS OFF, de jour, de nuit, réapparition, arrêt en plein milieu ; à la fin aucun objet, connexion ni boucle, ciel et lumière à l'identique ; positions de la boule, d'une coque ouverte, d'une tache et d'une roche en vol comparées aux formules de ses scripts ; modèle ou attribut manquant (ciels, `Pieces`, `Matieres`, images, charnière, place « fendu », fumée, coque, `Place`) : aucune erreur, ce qui manque ne s'affiche pas ;
- 18 mutants, un par règle, tous attrapés.

Typecheck : 28 / 1 avant et après, aucune erreur nouvelle.

Lancement `/c/StealAShop/.lancements-bancs/20261224-151637-ecc88cc6` : discovolcan, abuseaction, adminabuse, admin1612, l791, l880, l898, petitsmonde, portee, a128, a149, a318.
**Validation : OUI pour l'arbre src 5237421b627daad2c40c9f014d979678f0cbc0ad = commit ecc88cc6 (12 SUCCES)**
Aucune attente changée dans `abuseaction` ni `adminabuse`.

## Supposé, non vérifié

- Les modules client ont tourné sur le faux Roblox seulement, avec de faux modèles (pavés) : jamais dans Studio, jamais avec les vrais maillages. Le calcul des façades s'exécute sans erreur mais aucune tache de façade n'est contrôlée ; ses tranches de 1,5 ms ne se voient pas au banc (horloge figée). Pas de mutant propre à la réapparition (elle est jouée, sans erreur).
- « Deux clients, mêmes chutes » : prouvé par construction (points, heures et écarts publiés par le serveur ; éclats et gouttes à tirage fixe), pas par deux clients réels.
- Coût par image : non mesuré.
- Lecture de la place DEV (MCP, Edit) : `Assets/FX/Evenements` absent ; `FX_Event_Disco` porte Color1 à Color3 et une saturation de -0,45.
- `Contract/Models.luau` et `Net/Definitions.luau` non touchés (aucun remote : tout passe par des attributs répliqués) ; les modèles ne sont donc pas contrôlés par le ContractChecker.

## Fiche d'essai (Cantin, DEV publié avec les modèles ; environ 10 min)

Préparer : deux comptes, un sur téléphone ; panneau admin.
Faire : 1. DISCO « THIS SERVER », rester dans la rue d'une zone, attendre 15 s ; 2. changer de zone ; 3. STOP ; 4. METEOR SHOWER, regarder depuis le lobby puis aller casser un météore ; 5. refaire DISCO de nuit.
Observer : la boule au-dessus de sa rue s'ouvre et lâche sa caisse ; objets et caisses gardent leurs couleurs ; après STOP le ciel et la lumière sont ceux d'avant ; les roches partent du volcan, leur ombre arrive avant elles, la roche se fend puis s'ouvre.
Problème si : erreur rouge à la sortie, écran teinté, lumière qui reste sombre, roche dans un magasin ou sur un joueur, caisse introuvable, saccades sur téléphone.
Déjà vérifié auto : droits et nombre de caisses, places interdites, lumière remise, valeurs du mouvement.
Rendu et ressenti : Clément juge.

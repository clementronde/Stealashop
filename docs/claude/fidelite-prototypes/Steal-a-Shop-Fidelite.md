# Steal a Shop · Fidélité des prototypes

## 01 / Décision • Un seul rendu pour la démo et le jeu

**Recommandation à Cantin, Clément et Ironix · 15 décembre 2026**

> Clément valide une version précise du rendu. La démo et le jeu exécutent le même module visuel. Ironix raccorde ce module aux données, aux entrées et à la scène. Si le résultat visible ou audible change, Clément valide à nouveau le passage concerné.

### Ce que je garderais du § 6

L'interdiction de réinterpréter un visuel validé, le contrôle du fichier livré, les responsabilités séparées et l'activation en DEV. Je changerais l'unité copiée. Pour une ouverture de colis, il faut partager les courbes, les repères sonores, l'enchaînement, la composition de la carte et les règles visuelles de caméra. Le panneau de démonstration et les boutons de simulation restent des outils de Clément.

### L'exception à traiter maintenant

**Ouverture v22b.** Conserver la démo validée et le film d'origine. Si la reprise actuelle est presque terminée, la comparer avant de la refaire. Si des retouches dispersées restent nécessaires, extraire une fois la partie visuelle avec Clément, puis lui faire rejouer les trois cas. Une extraction peut modifier le résultat même si les constantes restent identiques.

**Pour la prochaine démo.** Clément livre dès le départ un module visuel indépendant, un petit lanceur et des scénarios. Ironix importe le module inchangé après revue. Aucun travail manuel de réapplication des mêmes corrections à chaque nouvelle version.

### Trois preuves complémentaires

| Question | Preuve à conserver |
|---|---|
| A-t-on livré le bon fichier ? | Identifiant de révision, empreinte du module et liste des dépendances. |
| Le jeu le pilote-t-il correctement ? | Même scénario, mêmes repères, entrées et valeurs observées à l'écran. |
| Le joueur voit-il et entend-il le rendu attendu ? | Extraits synchronisés en Play, validation de Clément et test de Cantin. |

**Périmètre.** Les 36 démos, les 15 reprises et le détail de la v22b proviennent du brief. Je n'ai pas inspecté le dépôt, les films ni la place. Les incidents ci-après sont des hypothèses à tester. Les liens renvoient à la documentation Roblox. Les seuils, interfaces et responsabilités sont mes propositions.

## 02 / Risques • Ce qui peut changer le résultat du jeu

**Priorité décroissante.** Chaque ligne présente une conséquence plausible suivie de la parade. « Bloquant » signifie que je suspendrais l'activation de l'effet concerné.

### 1 · Bloquant — Récompense liée à la fin de l'animation

**Risque.** Une coupure après le tirage fait perdre l'objet. Une nouvelle tentative le donne deux fois. Une animation lente prolonge par accident la protection contre le vigile.

**Parade.** Documenter le moment de l'engagement serveur. Avant lui, traiter l'abandon selon la règle actuelle. Après lui, une erreur du rendu ne relance jamais le tirage. Réconcilier la même opération au retour, y compris si une nouvelle session commence. Tester déconnexion et sauvegarde autour de cet instant. Séparer sortie de cinématique, contrôle du joueur et attribution. [Validation côté serveur](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### 2 · Bloquant — Le résultat arrive au mauvais moment

**Risque.** L'ordre des événements réseau ne garantit pas que la scène ou ses attributs soient déjà à jour. Une réponse de A peut être traitée par l'écran de B. Envoyer le lot final trop tôt peut aussi le dévoiler avant la fin des appuis.

**Parade.** Identifier l'ouverture et chaque phase. Le serveur valide les appuis, ignore les doublons et envoie un résultat cohérent dès qu'il est définitif. Le client rejette toute réponse périmée. L'effet de pression peut être immédiat. Réserver « PERFECT » à un succès confirmé. [Ordre de réplication](https://create.roblox.com/docs/scripting/attributes) · [Portée des garanties réseau](https://create.roblox.com/docs/scripting/events/remote)

### 3 · Bloquant — Même code, mauvaise probabilité affichée

**Risque.** La démo et le jeu peuvent tous deux afficher un faux « 1 IN N » si le calcul utilise la chance après le tirage, une autre zone, ou confond la probabilité d'un objet avec celle de sa rareté. Une feinte peut déclencher « NEW! » ou une annonce par erreur.

**Parade.** Écrire ce que mesure la cote et son arrondi. Figer les valeurs du tirage côté serveur. Les exemples du défilement restent décoratifs. Vérifier séparément le résultat reçu, le résultat affiché et l'objet réellement obtenu, avec un cas attendu calculé indépendamment.

### 4 · Bloquant — Un script d'essai devient exécutable en jeu

**Risque.** Du code au chargement du module démarre un effet même interrupteur coupé. Un état partagé croise les ouvertures. Un objet importé embarque un script oublié.

**Parade.** Revoir le module et ses dépendances avant import. Refuser les effets au chargement, les appels réseau depuis le rendu, les dépendances dynamiques opaques et les scripts dans les modèles. Un état par lecture. Valider aussi le chemin désactivé. [Exécution et réutilisation d'un ModuleScript](https://create.roblox.com/docs/reference/engine/classes/ModuleScript)

## 03 / Risques • Ce qui déforme l'expérience

### 5 · Élevé — Ancienne caméra rétablie après une capture

**Risque.** Une ouverture termine son fondu alors que la poursuite a repris la caméra. Le HUD réapparaît pendant une autre cinématique ou reste caché après la mort. Deux animations ciblant la même propriété peuvent se remplacer.

**Parade.** Un seul responsable par ressource. Chaque session reçoit un droit temporaire. À la fermeture, elle ne rend que ce qu'elle contrôle encore. Recalculer l'état courant du HUD, du son et de la caméra. Tester la réapparition avec les deux valeurs de `ResetOnSpawn` et rattacher la nouvelle interface si nécessaire. [Caméra](https://create.roblox.com/docs/workspace/camera) · [Tween](https://create.roblox.com/docs/reference/engine/classes/Tween) · [StarterGui](https://create.roblox.com/docs/reference/engine/classes/StarterGui)

### 6 · Élevé — Le magasin ou l'objet disparaît pendant l'effet

**Risque.** Le rayon est vidé au moment de la prise, ou un élément de la scène sort de la zone chargée. La caméra vise un point disparu. Un spectateur reçoit le HUD privé de l'ouvreur.

**Parade.** Capturer avant retrait le repère local et les dimensions nécessaires. Tester une scène tournée, un plafond bas et deux magasins différents. Réserver caméra, entrées et carte à l'ouvreur. Prévoir une présentation locale approuvée si l'ancre disparaît. Ne jamais bloquer sur son retour. [Chargement dynamique des instances](https://create.roblox.com/docs/workspace/streaming)

### 7 · Élevé — Premier passage raté, suivants impeccables

**Risque.** Un des neuf sons, une image ou une animation fonctionne dans la démo mais arrive après son repère, ou manque dans une autre expérience. Un premier chargement lent décale le reste.

**Parade.** Vérifier les autorisations par expérience. Précharger les ressources essentielles en amont avec une échéance côté application. Ignorer un retour tardif après clôture. Un accent audio manquant ne doit pas retarder la révélation. Contrôler l'audio réellement enregistré. [ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider) · [Chargement d'un son](https://create.roblox.com/docs/reference/engine/classes/Sound) · [Autorisations audio](https://create.roblox.com/docs/audio/assets)

### 8 · Élevé — Rendu dépendant des images par seconde

**Risque.** Des pas cumulés par image allongent la scène. Un saut de temps rate ou répète un effet. Des connexions survivent aux annulations.

**Parade.** Évaluer les courbes depuis le temps écoulé de la phase. Détecter le franchissement des repères, définir lesquels ignorer si plusieurs sont dépassés. Fermer connexions, tâches, animations et clones à chaque sortie. Mesurer les pics et la dérive sur téléphone. [Ordonnanceur](https://create.roblox.com/docs/performance-optimization/microprofiler/task-scheduler) · [Mémoire](https://create.roblox.com/docs/performance-optimization/improve)

## 04 / Livraison • Une version que les deux équipes peuvent rejouer

### 9 · Important — Texte coupé ou inconfort sur téléphone

**Risque.** Un titre long, un autre ratio ou l'encoche masquent la rareté. Un flash et une secousse validés sur PC gênent certains joueurs.

**Parade.** Faire signer à Clément une variante réduite, sans secousse ni flash agressif, qui garde les mêmes informations. Tester petit écran, grands textes, zone sûre et jeu muet. Prévoir une confirmation lisible sans couleur seule. Comparer chaque variante à sa propre référence. [Accessibilité](https://create.roblox.com/docs/production/publishing/accessibility) · [Zones sûres](https://create.roblox.com/docs/reference/engine/enums/ScreenInsets) · [PlayerGui](https://create.roblox.com/docs/reference/engine/classes/PlayerGui)

### 10 · Important — Le fichier reste identique, la scène dérive

**Risque.** Le même nom d'écran désigne désormais un autre parent ou une autre échelle. Deux versions des réglages coexistent. Le film v22b correspond à un autre script que le fichier v22. Une synchronisation du code ne prouve pas l'identité des modèles de Studio.

**Parade.** Relier chaque validation à un commit, une version de place et un manifeste. Pour les éléments critiques, compléter le contrat de noms par la classe, le parent, l'unicité, le pivot ou la taille attendue et les identifiants des ressources. [Périmètre de Script Sync](https://create.roblox.com/docs/scripting/sync)

### Ce que Clément remet à Ironix

| Élément proposé dans tools/clement/ | Contenu et responsable |
|---|---|
| Rendu.luau | Clément possède couleurs, courbes, composition, règles de caméra et repères audio. Aucune exécution au chargement. |
| Apercu.luau et Cas.luau | Lanceur Edit ou Play DEV, modèles d'essai, appuis simulés datés, exemple d'échec et de feinte. Jamais importés en jeu. |
| Fiche de livraison | Révision signée, prérequis, écran, ancres, unités, cas, assets, paramètres, référence réduite et liens vers les films. |
| Liaison existante | Clément valide le rendu. Ironix valide la sécurité et le raccordement. Cantin joue et décide de l'activation. |

**Propriété du code.** Le rendu source reste chez Clément. Ironix importe une révision explicitement approuvée dans le dossier client suivi par Git. Il maintient l'adaptateur séparé, les tests et la fiabilité du module livré. Une correction visuelle repart chez Clément. Aucun script dans l'écran ou le modèle. Aucun agent ne synchronise sa propre copie avec la place active.

## 05 / Intégration • Le parcours d'une ouverture v22b

**But du pilote.** Une seule ouverture, une seule attribution, une seule mise en scène visible pour le joueur. Les noms de phases et de données ci-dessous sont proposés. Les durées et les points d'appui restent ceux que Clément confirmera.

### Avant le premier changement

1. Retrouver la révision précise jouée par `_G.VFX015_DEMO`. Vérifier le lien entre le nom v22, la mention v22b, le film et le magasin. Conserver les trois exécutions d'origine.
2. Enregistrer pour chaque cas les données, l'ordre des objets de passage, les appuis et les variantes aléatoires. Une graine seule ne garantit pas qu'un futur code effectuera les mêmes tirages décoratifs.
3. Dresser la liste des accès directs à la scène, au temps, à la caméra, aux entrées, aux sons et aux contrôleurs. Classer chaque accès en « visuel de Clément », « service du jeu » ou « démo uniquement ».

### Qui fait quoi pendant la lecture ?

| Moment | Ironix et le serveur | Rendu de Clément |
|---|---|---|
| Début | Choisir l'ancien ou le nouveau chemin une fois. Créer la session, acquérir les ressources et vérifier la scène. | Construire la vue à partir du repère et des modèles fournis. |
| Appuis | Transmettre les gestes réels. Valider côté serveur et dater les confirmations. | Afficher la pression, puis le succès et la chance confirmés. |
| Réponse tardive | Ne jamais inventer un résultat. Distinguer attente, refus et résultat déjà acquis. | Jouer une attente approuvée à un point stable, sans étirer le reste. |
| Révélation | Fournir le résultat définitif et sa cote, puis rapprocher l'inventaire de l'état serveur. | Jouer les feintes prévues et la vraie carte une seule fois. |
| Fin ou interruption | Invalider la session, restituer les contrôles selon l'état courant. Réconcilier tout résultat engagé. | Détruire ses seuls effets, même sur erreur. Une seconde fermeture reste sans effet. |

### Comment contrôler la copie

**Cible durable.** Copier uniquement les fichiers approuvés depuis un commit figé. Vérifier leur empreinte et celle des dépendances prévues. Interdire les modifications directes de la copie. Si Git transforme CRLF/LF, fixer une règle de fin de ligne commune avant de comparer.

**Transition v22b.** Conserver le fichier source intact et un correctif Git court, relu et versionné. Recréer la sortie depuis cette paire et la comparer intégralement. Échouer si la source change. Un commentaire `ADAPT` documente la raison, il ne dispense jamais du contrôle. Désactiver l'interrupteur doit empêcher tout nouveau départ de la v22b. Tester le retour à l'ancien chemin sans double lancement.

## 06 / Gabarit • Un contrat Luau à transmettre à Clément

### Le jeu prépare, le module dessine

Le kit joint illustre uniquement la révélation après confirmation. Chaque appel à `play` crée une session. La démo fournit des données fictives et une vue d'essai. Le client fournit un résultat validé et sa propre vue. L'interface de la vue ne doit pas devenir un second endroit où Ironix choisit les courbes, les tailles ou les effets.

~~~lua
--!strict
-- Extrait de Reveal.luau. Les deux valeurs sont illustratives.
local function sample(elapsed: number, reduced: boolean): number
    if reduced then return 1 end
    return math.clamp(elapsed / 0.30, 0, 1)
end

-- Dans la session, le drapeau fired est local à cette lecture.
-- view.paint reçoit une opacité de 0 à 1.
view.paint(label, sample(elapsed, reduced))
if not closed and not fired and elapsed >= 0.15 then
    fired = true
    view.accent()
end
~~~

**Interface de l'exemple.** `step(secondes)` évalue la phase et renvoie vrai à la fin. L'hôte appelle ensuite `close()`, également en cas d'erreur, de capture ou d'interruption. Les appels à la vue sont synchrones et bornés. L'hôte protège aussi ses propres ressources si l'initialisation ou le nettoyage échoue.

### Pour la vraie ouverture

- Ajouter des phases explicites et fournir des événements d'appui confirmés à la bonne phase. Pour la démo, rejouer les mêmes événements depuis le scénario. Horloge relative à chaque phase et progression monotone.
- Les helpers purement visuels sont livrés avec le module. Le code d'intégration fournit les instances, le service de caméra et les informations du joueur. Les deux environnements testent également les vraies vues.
- Exclure du rendu les écritures de profil, le tirage, les appels réseau, `_G`, les adresses de magasin en dur, les panneaux de test et la détection du mode Edit. Autoriser les outils de Studio dans le lanceur uniquement.
- À la fermeture, arrêter le pilotage avant de libérer la vue. Tout rappel différé vérifie qu'il appartient toujours à la session courante.

**Ce qui a été exécuté.** Luau CLI 0.750, analyse stricte des trois fichiers et 23 contrôles sur une fausse vue. Le changement volontaire du seuil de 150 à 160 ms dans une copie a fait échouer le contrôle attendu. Aucun résultat de rendu Roblox ne peut en être déduit. [Luau CLI](https://github.com/luau-lang/luau/releases/tag/0.750)

## 07 / Preuves • Comparer ce que le joueur voit et entend

### Premier passage avec les moyens actuels

**A. Référence historique.** Filmer la démo intacte en Edit. **B. Référence jouable.** Rejouer le module isolé en Play DEV avec les mêmes cas et un environnement fixé. **C. Jeu réel.** Rejouer les cas en DEV avec le contrôleur du jeu. A → B révèle une dérive d'extraction ou de contexte. B → C révèle un écart d'intégration. Garder un essai du vrai parcours serveur sans données forcées. Aucun accès de test en PROD.

Pour « Commun », « Or » et « Grosse », caler la caméra, le ratio, le personnage, la lumière, les assets, le texte et les réglages. Marquer l'instant zéro à l'écran. Comparer les temps depuis ce repère **et** les intervalles entre phases. Ne pas recaler séparément chaque plan au risque de masquer un retard.

| Point à arrêter dans le film | Observer à la sortie du rendu |
|---|---|
| Premier contact et premier succès | Position du couvercle, éclair, son, « PERFECT », valeur LUCK. |
| Fin de charge et éclatement | Durées, blanc, champ de caméra et premier objet réellement visible. |
| Défilement et éventuelle feinte | Ordre, vitesse, arrêt, reprise et fumée devant les objets. |
| Révélation et carte stabilisée | Objet, cote, poids, mutation, lisibilité, texte long et superposition. |
| Retour au jeu | HUD, caméra, son, contrôles et grâce du vigile selon la règle en vigueur. |

### Automatisation progressive

1. **Trace DEV.** Inscrire par repère la session, la phase, le temps cible et observé, les valeurs finales sur les instances, le cadrage relatif et l'identifiant du son demandé. Le module seul peut demander la bonne valeur puis un autre contrôleur peut l'écraser. Lire aussi le résultat après les autres écritures.
2. **Comparaison hors ligne.** Extraire les mêmes images des MP4. Comparer les zones fixes du HUD et de la carte, générer une superposition et une carte des différences. Masquer uniquement les éléments aléatoires documentés. Vérifier la lisibilité à travers la fumée sans masquer la fumée. Écouter les neuf sons et mesurer les attaques sur la piste enregistrée.
3. **Seuils de départ proposés.** Texte et ordre exacts. Sur une même configuration à 60 images/s, alerter à plus de 2 pixels sur les ancrages UI ou 2 images sur un repère. Rejouer trois fois la référence pour estimer le bruit. Ne pas imposer un seuil de pixels universel à la 3D.

[Captures client](https://create.roblox.com/docs/reference/engine/classes/CaptureService) · [Temps par image](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Tests Studio](https://create.roblox.com/docs/studio/testing-modes)

## 08 / Validation • Quand passer au prototype suivant ?

### Matrice minimale du pilote

| Essai | Condition de réussite |
|---|---|
| Interrupteur coupé puis bascule en cours | Ancien comportement au départ si coupé. Une seule session conserve la main. Aucun second tirage. |
| Trois cas PC, dont un appui raté en plus | Clément compare les films et signe le résultat. Les corrections sont expliquées et datées. |
| Deux joueurs proches, deux ouvertures | Chacun garde ses commandes, ses sons privés et son résultat. Un témoin ne reçoit aucun HUD d'ouverture. |
| Réponse lente, capture, mort et reconnexion | Tester avant et après engagement. Aucune attribution double, aucune perte après engagement, aucun contrôle bloqué. |
| Nouveau lieu, ancre absente, son indisponible | Fin sûre, signal de diagnostic, absence de scène parasite. En cas de défaut critique, retour à la présentation approuvée. |
| Téléphone, texte long, mode réduit, son coupé | Cantin peut terminer sans aide. Aucun geste masqué, aucun indice exclusivement sonore. |
| Vingt ouvertures de suite, dont cinq annulées | Comparer les pics, connexions, objets et mémoire après stabilisation avec le début du test. Examiner toute croissance persistante. |

Le simulateur d'appareil aide au cadrage. Mesurer aussi sur un vrai téléphone et simuler le réseau dans Studio. [Modes de test](https://create.roblox.com/docs/studio/testing-modes) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)

### Arbitrer les 36 démos et les 15 reprises

**Migrer en premier** la v22b puis un effet fréquent dont l'écart est confirmé, par exemple un gain volant si sa trajectoire diverge. **Corriger un paramètre** si une valeur isolée suffit et si l'origine reste unique. **Garder** une reprise fidèle, stable et peu coûteuse. **Redemander une référence** si deux versions se contredisent. Un risque d'achat, de sauvegarde ou de contrôle bloqué passe avant tout écart cosmétique. Conserver une ligne par prototype dans la liaison existante.

### Règle des replis

- **Décoration facultative** — omettre l'effet et signaler une fois le manque. En DEV, montrer un diagnostic clair à l'équipe.
- **Information ou action indispensable** — garder un état minimal validé par Clément ou l'ancien écran fiable. Préserver la sortie et l'accès au résultat déjà acquis.
- **Achat ou valeur inconnue** — ne jamais inventer un prix, une probabilité ou un succès. Désactiver l'action ambiguë jusqu'à confirmation.

**Feu vert.** Ironix joint la révision, les bancs et les anomalies. Clément signe la fidélité. Cantin joue et décide de l'activation. Une nouvelle référence exige une validation explicite, jamais une mise à jour automatique après un échec.

# Réponse de l'IA de Clément au brief « publier le DEV en PROD proprement »

Écrit le 12/12/2026, en réponse à `docs/claude/notes/2026-12-12_brief-autre-ia-publication-dev-prod.md`.
Ont été lus aussi : l'étude `2026-12-12_publication-prod-un-clic.md` (pistes 1 à 4), et la doc Roblox et le DevForum
consultés le 12/12 (liens au § 4). Rien n'a été fait dans Studio, sur Roblox ou sur un compte.

Signes utilisés : **[sûr]** = écrit dans la doc Roblox ou dit par un employé Roblox (lien au § 4) ;
**[supposé]** = déduit ou rapporté par des développeurs, à prouver par un essai.

---

## 1. En bref

1. **Solution recommandée : « DEV propre + Atelier ».** On ajoute une 2e place dans l'univers DEV (l'« Atelier »). Tout le
   brouillon de Clément (sauvegardes de la map, prototypes, dossiers « _ ») y vit. La place de départ du DEV ne garde que
   le jeu. Cantin publie alors **directement depuis le DEV** par « Publier sur Roblox sous… », sans copie et sans nettoyage.
2. Un garde-fou évite d'avoir à faire confiance aux habitudes : le ContractChecker met **en rouge** tout dossier « _ » non vide
   et tout `MapBackups` dans la place de départ du DEV. Un rouge, on ne publie pas : on déplace d'abord vers l'Atelier.
3. Aucun code ne tourne en PROD pour nettoyer (la piste refusée par Cantin n'est pas utilisée), aucune clé d'API.
4. **En secours, pour un correctif urgent quand le DEV n'est pas propre** : enregistrer le DEV avec une note, ouvrir cette
   version en « copie locale » depuis l'historique des versions (une copie dans le cloud, rien sur le disque, rien ne
   touche Clément), y lancer `prod-check` en mode « retirer », publier sous PROD.
5. Les packages et l'Open Cloud ne sont pas recommandés aujourd'hui : trop de gestes pour Clément (packages), clé
   personnelle puissante et inconnues non levées (Open Cloud). Détails au § 2.3 et dans les réponses du § 3.

---

## 2. Les solutions, classées

### 2.1 Solution A (recommandée) : DEV propre + place « Atelier » dans l'univers DEV

**Principe**

- Un univers peut avoir plusieurs places **[sûr]**. Chaque place a sa propre limite de 100 Mo **[sûr]** (Roblox conseille même
  de découper en plusieurs places quand une place grossit trop).
- La place de départ du DEV (131580149465482) devient la **copie exacte de ce qui part en PROD** : map, Assets, UI, code,
  `AnimRigs` et `RBX_ANIMSAVES` (ServerStorage, jamais envoyés aux joueurs, à garder).
- Une 2e place « Atelier » du même univers garde : `MapBackups`, `_RANGE_*`, `_ANCIENNES_ZONES`, `_PROTO*`, `_PREVIEW_*`,
  `_UI_RETIREE`, `_ARBRES_REMPLACES`, `_GREYBOX_REMPLACE`, `_HUB_RETIRE`, `Previews` si inutile au jeu, et tout essai
  en cours. Elle a les mêmes collaborateurs (même univers, même groupe) **[supposé : à voir à la création]**.
- Si `MapBackups` seul approche les 100 Mo, il va dans une 3e place « Archives » (ou dans le LAB). Rien ne se supprime.
- « Publier sur Roblox sous… » depuis une session Team Create publie vers la cible et garde la place source ouverte
  **[sûr, staff Roblox 2024]**. La publication d'un univers vers un autre a été corrigée le 01/04/2026 **[sûr]**.

**Mise en place, une seule fois**

| Étape | Qui | Détail |
| --- | --- | --- |
| 1 | Clément (accord) | Donner son accord : c'est son espace. Choisir ce qui reste dans le DEV (par défaut : seulement ce que le jeu lit, plus `AnimRigs`, `RBX_ANIMSAVES`, `_INBOX_CLEMENT` vide). |
| 2 | Cantin ou Clément | Studio, DEV ouvert : **Affichage > Gestionnaire d'assets > Places > clic droit dans le vide > Add New Place**, puis **clic droit > Rename** « Atelier ». (Même chose pour « Archives » si besoin.) |
| 3 | Assistant IA | Mesurer le poids de chaque dossier à déplacer (méthode au § 3, question 4) pour savoir si `MapBackups` tient dans l'Atelier. |
| 4 | Clément (ou l'IA, avec le jeton Studio) | **Enregistrer le DEV avec une note** (Ctrl + Alt + S, note « avant déménagement vers l'Atelier ») : c'est le point de retour. |
| 5 | Clément + IA | Ouvrir l'Atelier (double-clic dans le Gestionnaire d'assets : nouvelle fenêtre Studio). Copier chaque dossier du DEV (Ctrl + C), le coller au même endroit dans l'Atelier (Ctrl + V), enregistrer l'Atelier, compter les objets des deux côtés. **Seulement ensuite** retirer le dossier du DEV. Un dossier à la fois, du plus petit au plus gros. |
| 6 | Ironix | ContractChecker : rouge si la place de départ du DEV contient `MapBackups`, un dossier « _ » non vide hors `_INBOX_CLEMENT` vide, un `Script` actif hors des dossiers de code (sauf `FX_*`), ou une source avec `require(<numéro>)`, `loadstring`, `getfenv`. Orange pour un dossier de travail sans « _ ». (Reprend les règles de `prod-check.luau`, en lecture seule.) |
| 7 | Cantin | Couper le Team Create sur la PROD si ce n'est pas fait (une cible en Team Create a longtemps échoué sans message). |
| 8 | Cantin | Essai à blanc : « Publier sous » vers une place jetable privée du groupe, la rejoindre, contrôler (§ « À prouver »). |
| 9 | Chef de projet | Noter la règle dans la liaison et le journal des décisions : « le brouillon vit dans l'Atelier ; dans le DEV, seulement ce qui est fini ». |

**Habitude de Clément ensuite** : il ouvre l'Atelier (un double-clic dans le Gestionnaire d'assets) pour les essais et les
sauvegardes de map ; il colle dans le DEV un travail fini. Pour voir un essai à sa place dans la map, il travaille sur une
copie de la map dans l'Atelier, rafraîchie de temps en temps. Le copier-coller entre deux fenêtres Studio garde les objets
et leurs attributs **[supposé, usage courant ; à vérifier sur un modèle avec tags, attributs et SurfaceAppearance]**.

**Gestes de Cantin à chaque publication**

1. Dans le DEV déjà ouvert : lancer un Play, lire la sortie. **Aucune ligne rouge** (sinon : prévenir Clément, déplacer vers
   l'Atelier, recommencer). Claude vérifie aussi `git status` propre sur `main`, poussé.
2. Prévenir Clément (« je publie dans 5 min, rien de moitié fait dans la map »).
3. **Fichier > Publier sur Roblox sous…** → tuile « Steal a Shop » (groupe) → place de départ → **Écraser / Confirmer**.
4. Lire le message de Studio : il doit dire que la place cible est publiée et que l'on édite toujours le DEV.
5. Creator Hub > Steal a Shop > « … » > **Restart servers for updates** (ou une phrase à Claude si `universe:write` est accordé).

Environ 6 clics, 2 à 3 minutes avec le Play.

**Risques et parades**

| Risque | Parade |
| --- | --- |
| Clément laisse un essai dans le DEV | Le rouge du ContractChecker bloque la publication. On déplace vers l'Atelier (2 min), on republie. |
| Un travail à moitié fini dans `Map` part en PROD | Même risque qu'aujourd'hui. Règle : rien de moitié fait dans `Map` ; Cantin prévient avant de publier. |
| Perte pendant le déménagement | Version notée avant (étape 4), copie vérifiée par comptage avant tout retrait, un dossier à la fois. |
| Atelier au-delà de 100 Mo | Mesure avant (étape 3) ; sinon place « Archives » en plus, ou LAB. |
| Code pas à jour (Script Sync) | `git status` propre sur `main` avant publication ; fenêtre Drafts vide. |
| Bug de « Publier sous » (déjà vu en 2023 et en mars 2026) | Lire le message de Studio ; vérifier dans l'historique des versions de la PROD qu'une nouvelle version publiée est apparue. |

**Retour arrière** : Creator Hub > Creations > Steal a Shop > Places > place de départ > **Version History > Restore** sur la
version précédente **[sûr]**. Attention : la restauration crée une nouvelle version mais **ne la publie pas toute seule**
pour une place publique ; il faut publier et redémarrer les serveurs **[sûr]**. Écrire ce geste dans la procédure.

**À prouver sur une place jetable**

- « Publier sous » depuis le DEV en Team Create vers une place d'un **autre univers** du groupe, en décembre 2026.
- Les collaborateurs du DEV ouvrent bien l'Atelier sans réglage en plus.
- Copier-coller entre places : tags, attributs, `SurfaceAppearance`, unions, `PackageLink` conservés.
- Le poids du DEV propre (cible : très en dessous de 100 Mo).

### 2.2 Solution B (secours, correctif urgent) : copie depuis l'historique des versions

**Principe** : au lieu d'« Enregistrer dans un fichier » puis de rouvrir, on ouvre une version enregistrée du DEV en
**copie locale** (une nouvelle session Studio, hors Team Create) **[sûr]**. On peut y nettoyer sans toucher au DEV de
Clément, puis publier sous PROD. Aucun fichier sur le disque. Sert quand le DEV n'est pas propre (solution A pas encore en
place, ou un dossier oublié un soir de correctif).

**Mise en place une fois** : aucune, sinon un essai (ci-dessous) et `prod-check.luau` à jour.

**Gestes de Cantin**

1. DEV ouvert : Play de contrôle (aucun rouge hors dossiers « _ »), `git status` propre sur `main`.
2. **Ctrl + Alt + S** (enregistrer avec une note) : « candidat PROD + date ».
3. **Fenêtre > Version History** → trouver la note → **⋮ > Open Local Copy** : une 2e fenêtre Studio s'ouvre.
4. Dans cette fenêtre, dire à Claude « nettoie pour la PROD » : il lance `tools/prod-check.luau` en lecture, puis en
   mode « retirer », et donne les comptes.
5. **Fichier > Publier sur Roblox sous…** → Steal a Shop → place de départ → Confirmer.
6. Fermer la copie sans l'enregistrer ; redémarrer les serveurs.

Environ 12 gestes, 5 minutes.

**Risques et parades**

| Risque | Parade |
| --- | --- |
| Droit d'ouvrir une ancienne version pour un membre du groupe qui n'est pas propriétaire. Un employé Roblox a écrit en février 2025 que seul le propriétaire le pouvait ; un message plus récent dit que c'est corrigé pour ceux qui peuvent éditer les jeux du groupe ; des soucis restent signalés avec les nouveaux rôles de groupe **[sûr pour les messages, statut 2026 non prouvé]** | Essai par Cantin avant d'en avoir besoin. Si refus : vérifier que son rôle a « Create and edit community experiences » ; sinon c'est Clément (propriétaire) qui ouvre la copie. |
| « Open Local Copy » ne fait rien (bug signalé en 2026) **[sûr pour le signalement]** | Relancer Studio ; sinon revenir à l'ancienne méthode (enregistrer dans un fichier). |
| La version contient-elle le code de Script Sync tel que sur le disque ? **[supposé : oui, si la session Team Create a bien enregistré]** | Claude compare les sources de la copie avec `src/` de `main` avant publication. |
| Le nettoyage est oublié | Claude refuse de dire « prêt » tant que `prod-check` n'est pas vert. |

**Retour arrière** : le même que A.

**À prouver** : Cantin ouvre une copie locale d'une version du DEV ; publication sous une place jetable ; comparaison du code.

### 2.3 Solution C (plus tard, non recommandée aujourd'hui) : une PROD faite de packages

**Principe** : la map, les Assets et chaque écran d'UI deviennent des packages du groupe. La PROD ne contient que ces packages et
le code. Clément publie un package quand son travail est fini ; Cantin ouvre la PROD, les packages se mettent à jour,
il publie.

**Pourquoi pas maintenant**

- La mise à jour automatique d'un package se fait **à l'ouverture de la place dans Studio**, pas en jeu **[sûr]**. Il faut donc
  ouvrir la PROD dans Studio et la publier à chaque fois : pas moins de gestes que la solution A.
- « Update All » enregistre les places choisies **mais ne les publie pas** **[sûr]**.
- Une copie modifiée ne se met plus à jour toute seule **[sûr]** ; un package imbriqué doit être publié avant son parent
  **[sûr]** ; il ne faut jamais supprimer ni déplacer le `PackageLink` **[sûr]**. Ce sont autant de pièges pour Clément.
- Lighting, Terrain et les réglages des services ne se mettent pas en package **[supposé : un package est un objet et ses
  enfants, pas un service]**.
- Aucune limite de taille d'un package n'est écrite dans la doc ; des bugs de mise à jour entre places sont signalés en 2026
  **[sûr pour les signalements]**.
- L'intérêt réel : seul ce que Clément a **publié** part en PROD (le travail à moitié fait reste chez lui). On peut y venir plus
  tard pour une partie (par exemple la map d'une nouvelle zone), si la solution A ne suffit pas.

---

## 3. Réponses aux 6 questions du § 9

**1. Publier une copie filtrée de la place ouverte, sans copie locale : existe-t-il une façon officielle ?**
Non **[sûr pour ce qui est documenté]**. « Publier sous » publie toute la session. Un plugin ne peut pas lancer la publication :
`StudioPublishService:PublishAs` n'est pas ouvert aux plugins (demande toujours ouverte sur le DevForum). `SavePlaceAsync` ne sert
qu'en jeu. La façon éprouvée est donc de **rendre la source propre** (solution A). La seule copie « sans fichier » officielle est
l'**Open Local Copy** de l'historique des versions (solution B).

**2. Les packages pour une map de 50 000 objets et une UI de 11 000 objets ?**
Possible en théorie (« any single object or any single parent and children branch » **[sûr]**), mais non recommandé ici : mise à
jour seulement à l'ouverture dans Studio, copies modifiées figées, ordre de publication des packages imbriqués, partage à régler
par groupe ou par rôle, aucune limite de taille écrite, bugs signalés en 2026. Les droits : le package appartient au groupe (le
choisir à la création, le propriétaire ne se change pas ensuite **[sûr]**). Voir § 2.3.

**3. Une 2e place « Atelier » dans l'univers DEV : comment la rendre aussi simple pour Clément ?**
- Création : Gestionnaire d'assets > Places > Add New Place **[sûr]**. Ouverture : double-clic, une fenêtre de plus.
- Même univers, même groupe : mêmes collaborateurs, mêmes assets utilisables **[supposé, à voir à la création]**.
- Garder dans l'Atelier une copie de la map, pour essayer en place ; la rafraîchir après chaque gros changement de la map.
- Une seule règle : « dans le DEV, seulement le fini ». Le rouge du ContractChecker la rappelle.
- `_INBOX_CLEMENT` peut rester dans le DEV, à condition d'être vide au moment de publier (Ironix le vide déjà).

**4. Mesurer la taille de la place DEV ; à partir de quand c'est un problème ?**
- Limite dure : **100 Mo (104 857 600 octets)** ; au-delà, « Save to Roblox » et « Publish to Roblox » peuvent échouer **[sûr]**.
- Mesure officielle : **Fichier > Enregistrer dans un fichier** en `.rbxl` (binaire), puis regarder la taille du fichier ; la taille
  envoyée par Studio est un peu plus petite **[sûr]**. À faire une fois, puis supprimer le fichier.
- Mesure par dossier, sans fichier : l'assistant IA peut appeler `SerializationService:SerializeInstancesAsync({dossier})` dans Studio ;
  la méthode rend un `buffer`, et `buffer.len` donne le poids du dossier en `.rbxm` **[sûr pour l'API ; supposé pour l'égalité
  avec le poids réel dans la place, et pour le temps que prendra `MapBackups`]**.
- Démarrage du serveur : aucun seuil officiel trouvé. Plus le fichier est lourd, plus le serveur met de temps à le charger
  **[supposé]** ; ServerStorage n'est pas envoyé aux joueurs, donc l'effet est surtout côté serveur et côté Studio.

**5. Peut-on vider `MapBackups` en s'appuyant sur l'historique des versions ?**
- Pas de durée de conservation écrite dans la doc **[sûr : absente]**. Des pertes de versions ont été signalées sur le DevForum.
- On ne récupère pas un modèle seul : on ouvre toute une ancienne version (Open Local Copy) et on y copie le modèle
  **[sûr pour Open Local Copy ; supposé pour le copier-coller]**, avec les limites de droits et de bugs de la solution B.
- Depuis février 2026, on peut nommer une version (« Save with notes ») et la retrouver par recherche **[sûr]**.
- Conseil : **ne pas vider `MapBackups` en se fiant à l'historique seul**. Le déplacer dans l'Atelier ou une place « Archives »
  (solution A), après une version notée. Avec l'accord de Clément.

**6. Open Cloud : téléchargement bloqué pour un membre non propriétaire ? Unions et SurfaceAppearance ?**
- Téléchargement (Asset Delivery) : rien de neuf trouvé en 2026. Les clés de groupe ne marchent pas ; une clé personnelle d'un membre
  dont le rôle a le droit de télécharger est la voie indiquée par Roblox ; un développeur a dû donner un droit d'admin « legacy »
  au rôle. Ce sont des routes « legacy », peu susceptibles de changer (staff) **[sûr pour les messages ; pas d'essai de notre côté]**.
- Publication : la doc dit toujours que l'API « ne met pas à jour » `PartOperation` (unions), `SurfaceAppearance`, `EditableImage`,
  `EditableMesh` et `BaseWrap`, et qu'il faut publier depuis Studio après les avoir modifiés ; une clé de groupe ne peut pas recevoir
  le droit de publier **[sûr]**. Notre map en contient : c'est un risque réel, que seul un essai lèverait.
- Conclusion : l'Open Cloud reste une piste « plus tard », comme dans l'étude du 12/12.

---

## 4. Tableau comparatif

| | A. DEV propre + Atelier | B. Copie de l'historique | C. Packages | Rappel : Open Cloud + Lune |
| --- | --- | --- | --- | --- |
| Gestes par publication | ~6 clics + Play | ~12 gestes | ~8 (ouvrir la PROD, publier) + publications de packages par Clément | 1 double-clic |
| Temps | 2-3 min | ~5 min | 5-10 min | ~2 min d'attente |
| Risque | Faible (rouge du ContractChecker) | Moyen (droits, bug du bouton) | Moyen (pièges des packages) | Élevé (clé, unions, SurfaceAppearance) |
| Mise en place | 1 à 2 h de déménagement + règle rouge + essai | Un essai | Plusieurs jours, habitudes nouvelles | 1 à 2 jours + essais |
| Clé d'API | Aucune (option `universe:write` pour redémarrer) | Aucune | Aucune | Personnelle, très puissante |
| Impact sur Clément | Brouillon dans l'Atelier (nouvelle habitude) | Aucun | Fort (publier chaque package) | Aucun |
| Code qui nettoie en PROD | Non | Non | Non | Non (nettoyage hors ligne) |

---

## 5. Sources

- Taille d'une place, 100 Mo, mesure par « Save to File », découpage en plusieurs places : https://create.roblox.com/docs/projects/place-files
- Historique des versions (Open Local Copy, Restore, pas de publication automatique) : https://create.roblox.com/docs/projects/version-history
- Nouvel historique des versions, notes et recherche (27/02/2026) : https://devforum.roblox.com/t/redesigned-place-version-history-in-studio/4451086
- Ancienne version réservée au propriétaire (staff, 20/02/2025) : https://devforum.roblox.com/t/cannot-open-older-version-of-experience/3115522
- Correction annoncée pour ceux qui éditent les jeux du groupe : https://devforum.roblox.com/t/version-history-doesnt-work-on-places-shared-with-me/3574697
- Soucis avec les nouveaux rôles de groupe : https://devforum.roblox.com/t/unable-to-open-previous-game-versions-after-switching-to-new-group-roles/3412702
- « Open Local Copy » qui ne fait rien (2026) : https://devforum.roblox.com/t/open-local-copy-does-nothing-in-roblox-studio/4749388
- Packages (création, mise à jour à l'ouverture, Update All sans publication, imbrication, PackageLink, propriétaire) : https://create.roblox.com/docs/projects/assets/packages
- Packages : changements non poussés aux serveurs en ligne : https://devforum.roblox.com/t/packages-phase-2-advanced-updates-beta/280679/11
- Places d'un univers, Add New Place : https://create.roblox.com/docs/production/publishing/publish-games-and-places
- `PublishAs` non ouvert aux plugins : https://devforum.roblox.com/t/expose-studiopublishservicepublishas-to-localusersecurity/2065965
- Publication Open Cloud (clé personnelle, types non mis à jour) : https://create.roblox.com/docs/cloud/guides/usage-place-publishing
- Téléchargement Open Cloud et groupes : https://devforum.roblox.com/t/api-endpoint-refusing-access-to-some-users-in-group/3590504 et https://devforum.roblox.com/t/creator-action-required-new-asset-delivery-api-endpoints-for-community-tools/3574403/87 et https://devforum.roblox.com/t/feedback-on-legacy-overview/3590572
- `SerializationService` (buffer, droits plugin ou Open Cloud) : https://create.roblox.com/docs/reference/engine/classes/SerializationService
- « Publier sous » et Team Create, et correction du 01/04/2026 : voir les liens de l'étude `2026-12-12_publication-prod-un-clic.md`.

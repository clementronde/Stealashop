# Publication DEV → PROD : secours par l'historique, publication d'un univers à l'autre, packages et protocole d'essai

Écrit le 12/12/2026 (fichier daté du 13/12, prévu pour la suite). Fait suite à
`2026-12-12_brief-autre-ia-publication-dev-prod.md` et `2026-12-12_reponse-ia-clement-publication-dev-prod.md`.
**Recherche seulement** : rien n'a été fait dans Studio, sur Roblox ni sur un compte.

Signes : **[sûr]** = écrit dans la doc Roblox (lien, date de mise à jour de la page) ou dit par un employé Roblox sur le
DevForum (lien, date) ; **[supposé]** = déduit, rapporté par des développeurs, ou absent de la doc : à prouver par l'essai
du § 6. Les pages de la doc citées ont toutes été mises à jour le 11/12/2026 (`last_updated: 2026-12-11`).

---

## 0. Ce qui change par rapport aux deux notes du 12/12

1. **Script Sync se détecte** : la classe `InstanceFileSyncService` (réservée aux plugins) donne l'état de synchro de chaque
   objet. C'est le garde-fou qui manquait (§ 1.4). **[sûr]**
2. **Rôle « Edit experiences » insuffisant** : il exclut « l'édition hors d'une session collaborative » et « l'enregistrement
   d'une place d'un jeu dans un autre ». Pour « Publier sous » vers la PROD (et sans doute pour travailler dans une copie
   locale), il faut **« Publish experiences »** (groupe) ou **« Edit and publish this experience »** sur la PROD. **[sûr pour le
   texte ; supposé pour la copie locale]**
3. **« Publier sous » depuis une place sans Team Create ouvre la cible** : depuis la copie locale (hors Team Create) vers la PROD
   (hors Team Create), Studio bascule sur la PROD après publication. Danger : un Ctrl + S ensuite écrit dans la PROD (§ 1.1).
   **[sûr, staff 2024]**
4. **Animations et sons d'un même groupe entre univers** : un bug de 2025 les bloquait après un « Publier sous » d'un univers
   de test vers la production ; Roblox l'a corrigé (message du 19/05/2026). À contrôler quand même dans l'essai. **[sûr pour le
   message]**
5. **Packages** : un bug ouvert (août à octobre 2026) marque « modifiés » les packages qui contiennent des textures ; nos
   magasins en ont. Raison de plus pour commencer petit (§ 5).

---

## 1. Solution de secours : historique des versions → copie locale → nettoyage → « Publier sous »

### 1.1 Les gestes exacts dans Studio

| # | Geste | Nom réel du menu | Source |
| --- | --- | --- | --- |
| 1 | Enregistrer une version nommée du DEV | **File > Save to Roblox with Notes** (Ctrl + Alt + S), saisir un nom et des notes, **Save** | [Version history](https://create.roblox.com/docs/projects/version-history) **[sûr]** |
| 2 | Ouvrir l'historique | **Window > Version History** (fenêtre ancrable) ; ou **Asset Manager > Places > clic droit > View History** | doc ci-dessus ; [annonce du 27/02/2026](https://devforum.roblox.com/t/redesigned-place-version-history-in-studio/4451086) **[sûr]** |
| 3 | Ouvrir la version en copie | **⋮** à côté de la version > **Open Local Copy** : « a copy of the place in a new Studio session » | doc ci-dessus **[sûr]** |
| 4 | Nettoyer | Claude, par MCP, dans **cette** fenêtre seulement, après les garde-fous du § 1.4 | — |
| 5 | Publier | **File > Publish As** (ancien libellé « Publish to Roblox As… », Alt + Shift + P ; en français « Publier sur Roblox sous… »), tuile « Steal a Shop », place de départ, **Overwrite** | [Publish games and places](https://create.roblox.com/docs/production/publishing/publish-games-and-places) **[sûr]** ; [fil de 2024](https://devforum.roblox.com/t/new-publish-to-roblox-as-behavior-reverts-changes/2849226) pour le raccourci |
| 6 | Fermer | Fermer la fenêtre **sans enregistrer** (voir l'avertissement ci-dessous) | — |
| 7 | Redémarrer | Creator Hub > Creations > Steal a Shop > **Configurations > Server management** > cocher la place > **Restart Servers** > cocher **Restart only servers with outdated versions** (option : **Delay server restart**, 1 à 60 min) > **Restart** | [Update games](https://create.roblox.com/docs/projects/update-games) **[sûr]** |

- Les notes de publication sont **facultatives** depuis le 06/03/2026 (elles avaient été rendues obligatoires le 27/02).
  **[sûr, même annonce]**
- La doc écrit aussi « **File > Save to Roblox As** » (dans la procédure de restauration) : les deux libellés existent ; le
  libellé exact dans le Studio de Cantin (en français) est à relever pendant l'essai. **[supposé]**
- **Avertissement** : selon le staff Roblox (SwirlTheNumbers, 23/02/2024), après « Publier sous », Studio **garde la source
  ouverte si le Team Create est allumé sur la source ou la cible** ; **sinon il ouvre la place que l'on vient d'écraser**. La copie
  locale n'est pas en Team Create, la PROD non plus : après l'étape 5, la fenêtre devient sans doute une session sur la **PROD**.
  Ne plus rien y modifier, ne pas faire Ctrl + S, fermer. **[sûr pour la règle de 2024 ; supposé pour la copie locale de 2026]**

### 1.2 La copie locale est-elle isolée de la session Team Create ?

- La doc dit seulement « une copie de la place dans une **nouvelle session Studio** ». Elle ne dit ni si elle est en Team Create,
  ni où elle est enregistrée. **[sûr pour le texte ; le reste est absent]**
- Ce qui est raisonnable : une copie locale n'a pas de session Team Create (il n'y a pas de serveur Team Create pour une copie).
  Un objet supprimé dedans ne disparaît donc pas du DEV. **[supposé : à prouver, étape E3 du § 6]**
- Bugs connus : jusqu'au 27/01/2026, seul le propriétaire pouvait ouvrir une ancienne version ; correctif annoncé par le staff
  (code4xp) : « Users with permission to edit the group experiences should be able to open old place versions »
  ([fil](https://devforum.roblox.com/t/version-history-doesnt-work-on-places-shared-with-me/3574697)). **[sûr]** Un bug
  « Open Local Copy ne fait rien » est ouvert depuis le 21/07/2026 ; cause trouvée par le staff : chemin Windows invalide après
  un renommage du compte Windows (erreur « code 193 » dans les journaux) ; pas de correctif publié
  ([fil](https://devforum.roblox.com/t/open-local-copy-does-nothing-in-roblox-studio/4749388)). **[sûr]** Le PC de Cantin a
  changé le 04/12 (dossier `C:\Users\ironi`) : à essayer avant d'en avoir besoin.

### 1.3 Script Sync dans une copie ouverte depuis l'historique

- La doc de Script Sync ne parle ni de copie locale, ni de fichier `.rbxl`, ni de « Publier sous ». Elle dit que Script Sync
  « se souvient de ce que vous synchronisiez et reprend automatiquement » quand on rouvre **la place**, selon le réglage
  **Auto resume sync on place open** ; en cas d'écart entre disque et Studio, le réglage **Resume conflicted sync on place open**
  vaut par défaut **Do not resume** (dialogue **Keep Studio / Keep Disk**)
  ([Script Sync](https://create.roblox.com/docs/scripting/sync)). **[sûr]**
- La copie locale est une autre place (pas l'Id du DEV) : la reprise automatique ne devrait pas s'y faire. **[supposé : à
  prouver, étape E3]**
- **Point critique** : la synchro est **dans les deux sens**. Si elle était active dans la copie, supprimer un script ou un dossier
  synchronisé le supprimerait **sur le disque**, donc dans le dépôt git. Le nettoyage ne touche jamais les 4 dossiers de code,
  mais on ne compte pas seulement là-dessus : garde-fou G4 ci-dessous.
- Seuls `Script`, `LocalScript`, `ModuleScript` et `Folder` sont synchronisés ; les autres objets d'un dossier synchronisé sont
  ignorés ; tags et attributs des scripts ne sont pas écrits sur le disque. **[sûr]**
- Le code de la copie est celui de la **version enregistrée**, donc ce qui était dans Studio au moment du Ctrl + Alt + S, et non
  forcément `main`. Si le mode **Drafts** est allumé (File > Experience Settings), un brouillon non validé (« Commit ») reste sur
  le disque local et n'est pas dans la version ([Team Create](https://create.roblox.com/docs/studio/team-create)). **[sûr pour
  Drafts ; supposé pour le reste]** → contrôle G8.

### 1.4 Garde-fous : le nettoyage refuse au moindre doute

Un outil (plugin, ou Claude par MCP) **refuse tout** si une seule de ces conditions échoue. Chaque contrôle est en lecture.

| # | Contrôle | Comment | Ce qui est prouvé |
| --- | --- | --- | --- |
| G1 | **Bonne fenêtre** | Claude appelle `list_roblox_studios` (MCP) : la fenêtre visée ne doit pas porter le nom, le `placeId` ni l'`universeId` du DEV, de la PROD, du TEST, du LAB ou de l'Atelier ; elle doit être la **seule** nouvelle fenêtre. En cas d'ambiguïté : arrêt et question à Cantin | Fait par l'outil MCP (champs `placeId`, `universeId`, `file`, `persistedToCloud`) **[sûr pour les champs ; valeurs d'une copie locale à relever]** |
| G2 | **Ids connus refusés** | `game.PlaceId` et `game.GameId` ne doivent valoir aucun des Id connus (DEV 131580149465482 / 10774974820, PROD 121215476173365 / 10774998269, TEST, LAB, Atelier). **Ne pas exiger `PlaceId == 0`** : pour une place non publiée, la doc dit que l'Id « correspond au modèle utilisé » | [DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel) **[sûr]** ; valeur réelle dans une copie locale **[supposé, relevée en E3]** |
| G3 | **Pas de version publiée** | `game.PlaceVersion == 0` (« 0 for all unpublished experiences ») | même page **[sûr pour la règle ; supposé pour la copie]** |
| G4 | **Aucune synchro Script Sync** | `#game:GetService("InstanceFileSyncService"):GetAllInstances() == 0`, et `GetStatus(x)` vaut `NotSynced` pour les 4 dossiers de code. Méthodes `PluginSecurity` | [InstanceFileSyncService](https://create.roblox.com/docs/reference/engine/classes/InstanceFileSyncService), [enum](https://create.roblox.com/docs/reference/engine/enums/InstanceFileSyncStatus) **[sûr]** ; accès depuis le Luau du MCP **[supposé]** |
| G5 | **Pas de Team Create** | `RunService:IsEdit()` vrai, `Players.LocalPlayer == nil`, `#Players:GetPlayers() == 0`, `game:FindService("NetworkClient") == nil` | Aucune API officielle ; méthode communautaire de 2019 ([fil](https://devforum.roblox.com/t/how-do-i-get-if-studio-is-in-teamcreate-and-the-userid-of-the-user-thats-in-teamcreate/227406)) **[supposé, à étalonner en E3 dans le DEV et dans la copie]** |
| G6 | **Pas de test en cours** | `RunService:IsRunning() == false` | **[sûr]** |
| G7 | **Témoin d'isolement** | L'outil crée `ServerStorage/_TEMOIN_COPIE_<heure>` dans la copie ; Claude lit le DEV ouvert (autre `studio_id`) : le témoin ne doit pas y apparaître. Le témoin est retiré par le nettoyage lui-même | **[supposé, à valider en E3]** |
| G8 | **Code = `main`** | Claude compare chaque script des 4 dossiers (chemin, classe, `RunContext`, longueur, empreinte du texte) avec les fichiers de `main` sur le disque ; `git status` propre et poussé | — |
| G9 | **Jamais dans le code** | Le nettoyage ne supprime rien sous les 4 dossiers de code, ni `AnimRigs`, ni `RBX_ANIMSAVES` ; il s'arrête si un objet à supprimer contient un objet dont `GetStatus` n'est pas `NotSynced` | — |
| G10 | **Rapport avant/après** | Comptes d'objets par service et par dossier avant et après ; liste des dossiers retirés ; le DEV relu après (comptes inchangés) | — |

Si G1 à G7 ne sont pas tous verts, **aucun** `Destroy()`. Le plus sûr reste G4 + G7 : l'un prouve l'absence de lien au disque,
l'autre l'absence de lien au DEV.

### 1.5 Peut-on préparer la publication pendant que Clément travaille dans le DEV ?

- **Oui avec cette solution** : la copie est figée au moment du Ctrl + Alt + S ; Clément continue dans le DEV, rien ne revient
  vers lui. **[supposé, à prouver en E3]**
- Limite : la version prend **l'état de la map à cet instant**, y compris un travail de Clément à moitié fait. Prévenir avant le
  Ctrl + Alt + S, ou choisir une version plus ancienne déjà notée.
- Avec « Publier sous » directement depuis le DEV (solution A de la note de Clément), c'est l'état **en direct** qui part : il faut
  que Clément ne soit pas au milieu d'un changement.

---

## 2. « Publier sous » d'un univers à l'autre depuis une session Team Create

**État actuel**

- Depuis une source en Team Create, la source **reste ouverte** après publication (staff SwirlTheNumbers, 23/02/2024,
  [fil](https://devforum.roblox.com/t/new-publish-to-roblox-as-behavior-reverts-changes/2849226)). **[sûr]** Rien de plus récent
  ne le contredit.
- **Bug mars 2026** : « Publish As » et « Save As » d'une place en Team Create vers un **autre univers** échouaient à chaque fois
  (début vers le 13/03/2026) ; correctif annoncé par le staff (DanceMonkeyPatty) le 01/04/2026, confirmé le 02/04
  ([fil](https://devforum.roblox.com/t/unable-to-publish-one-universe-to-another-universe/4525352)). **[sûr]**
- Bug voisin : « Publish As échoue la plupart du temps » (« Save Failed »), à partir du 20/03/2026, même correctif du 01/04 ;
  un développeur signale encore des échecs le 05/04 (place de 27 Mo, « Http Error: Timedout »), suivi par message privé, puis
  réussite le lendemain ([fil](https://devforum.roblox.com/t/publishing-to-roblox-as-fails-most-of-the-time/4548084)).
  **[sûr pour les messages ; état à fin 2026 non prouvé]**
- Cible en Team Create : un ancien bug (publication silencieusement ignorée) est marqué corrigé le 19/11/2020
  ([fil](https://devforum.roblox.com/t/publishing-to-a-team-create-place-from-another-place-will-always-silently-fail-to-publish/609734)).
  **[sûr]** On garde quand même la PROD **sans** Team Create (règle du brief) : c'est plus simple et le contrôle G1 en dépend.

**Conditions**

- Rôle : « Publish experiences » (ou « Edit and publish this experience » sur la PROD) — voir § 3. **[sûr]**
- La doc rappelle que les **exigences de sortie** (« release requirements ») s'appliquent à toute action de sortie, « y compris
  publier vers un autre jeu avec Publish As » ([Publish games and places](https://create.roblox.com/docs/production/publishing/publish-games-and-places)).
  **[sûr]** La PROD les remplit déjà (publique depuis le 11/12).
- Taille : 100 Mo par place (104 857 600 octets) ; au-delà, « Save to Roblox » et « Publish to Roblox » peuvent échouer.
  **[sûr, même page]**

**Ce qui est copié**

- Le modèle de données de la place (« stores the start place's data model as a `.rbxl` file »). **[sûr]**
- Pas les réglages de l'univers : nom, icône, gamepasses, produits, droits, DataStores, valeurs ConfigService, serveurs.
  **[supposé : ils vivent dans l'univers, pas dans le fichier ; aucune phrase de la doc ne le dit noir sur blanc]**
- Les packages : copiés comme objets avec leur `PackageLink` ; une copie modifiée part telle quelle, sans publier le package
  ([Packages](https://create.roblox.com/docs/projects/assets/packages)). **[sûr]**
- Les scripts de Script Sync : copiés comme les autres scripts, avec leur texte du moment. Le lien au disque, lui, n'est pas dans
  le fichier publié. **[supposé, à prouver en E2]**

**Effet sur la session source** : aucun changement attendu sur le DEV (il reste ouvert, les collaborateurs restent).
**[sûr pour l'ouverture ; supposé pour l'absence d'autre effet]**

---

## 3. Assets et permissions

**Assets du groupe utilisés par une place publiée dans un autre univers du même groupe**

- Asset Privacy ne règle que les images, decals et meshes ; audio, vidéo, modèles, MeshParts, animations et packages ont leurs
  propres règles ([Asset privacy](https://create.roblox.com/docs/projects/assets/privacy)). **[sûr]**
- La doc **ne dit pas** que les assets d'un groupe sont automatiquement utilisables dans tous les jeux du groupe. On peut donner
  l'accès à un jeu par son UniverseId (« Enter Universe IDs ») ; un accès donné ne se retire plus. **[sûr]**
- **Animations et sons** : bug signalé le 18/11/2025 (après « Publier sous » d'un univers de test vers la production du même
  groupe, les nouvelles animations et les nouveaux sons ne se chargeaient plus) ; staff (whereasthoughtfully, 19/05/2026) :
  « Internally, we have discovered and patched a bug for this behavior », pas revu depuis trois mois
  ([fil](https://devforum.roblox.com/t/group-animations-no-longer-automatically-accessible-across-group-experiences-causing-critical-production-failures/4079089)).
  **[sûr pour le message]** Notre cas est le même (DEV → PROD) : à contrôler à chaque essai, et après chaque lot d'animations neuves.
- Partage étendu aux images, meshes, MeshParts, modèles et packages des groupes (07/05/2025) ; les animations n'en font pas partie
  ([annonce](https://devforum.roblox.com/t/expanded-sharing-for-assets/3641687)). **[sûr]**
- Règle déjà connue : une animation se joue dans les jeux du **même propriétaire** (ici le groupe). La page officielle « Transfer
  animations » qui le dit renvoyait une erreur 404 le 12/12 : à relire quand elle reviendra. **[supposé pour la formulation 2026]**

**Permissions de rôle du groupe** ([Groups](https://create.roblox.com/docs/projects/groups), noms affichés dans le Creator Hub) **[sûr]**

| Action | Permission nécessaire |
| --- | --- |
| Éditer le DEV et l'Atelier en Team Create | **Edit experiences** (groupe), ou **Edit this experience** sur l'univers DEV. Les droits sont par **jeu (univers)** : l'Atelier, place du même univers, a donc les mêmes droits que le DEV **[supposé pour ce dernier point]** |
| « Publier sous » vers la PROD | **Publish experiences** (groupe), ou **Edit and publish this experience** sur la PROD ([annonce du 30/05/2025](https://devforum.roblox.com/t/grant-publish-access-to-specific-experiences-and-more/3670862)). « Edit experiences » exclut « d'enregistrer une place d'un jeu dans un autre » |
| Ouvrir une ancienne version (copie locale) | Pouvoir éditer les jeux du groupe (staff, 27/01/2026). Comme « Edit experiences » exclut aussi « l'édition hors d'une session collaborative », **Publish experiences** peut être demandé pour travailler dans la copie **[supposé]** |
| Redémarrer les serveurs | Non écrit dans la doc **[supposé : celui qui publie]** |
| Clés Open Cloud du groupe | **Manage API keys** |
| Partage des assets (audio, decals…) | **Manage development item permissions** |

Note : l'ancienne permission « Create and edit community experiences » s'appelle depuis le 09/09/2026 **« Manage access to this
group's resources »** (héritée, 2FA obligatoire, sera découpée plus tard)
([annonce](https://devforum.roblox.com/t/live-unified-roles-permissions-for-communities-and-creator-hub/4861700)). **[sûr]**

**À vérifier sur le Creator Hub (par Clément, propriétaire, ou Cantin s'il a le droit de voir les rôles)**

1. Communities > le groupe > **Roles** > rôle « Dev » : **Edit experiences**, **Publish experiences** cochés ou non ; **Playtest
   experiences**.
2. Creations > Steal a Shop (PROD) > **Permissions** : « Edit and publish this experience » pour le rôle « Dev » si « Publish
   experiences » n'est pas donné au niveau du groupe.
3. Même écran pour l'univers DEV (Atelier compris) : « Edit this experience ».
4. Creations > PROD > **Configurations > Places** : une seule place, et la page **Version History** visible par Cantin.
5. PROD : **Team Create coupé** (Studio, fenêtre **Live Collaborators > ⋯ > Disable Team Create** ; doc Team Create).
6. Pour 2 ou 3 animations et sons récents de la PROD : page de l'asset > **Permissions** : propriétaire = le groupe, et l'univers
   PROD n'est pas refusé.
7. Rôle « Dev » : âge vérifié pour le Team Create (exigence de la doc Team Create pour les collaborateurs et les propriétaires).

---

## 4. Retour arrière par l'historique des versions

- **Depuis le Creator Hub** : Creations > le jeu > **Configurations > Places** > la place > **Version History** > **Restore** à côté
  de la version > confirmer. **[sûr]**
- **Depuis Studio** : Window > Version History > ⋮ > Open Local Copy > **File > Save to Roblox As** > choisir la place > confirmer.
  **[sûr]**
- La restauration **crée une nouvelle version** et « does not automatically publish the changes ». Pour une place publique : ouvrir
  la place dans Studio, **publier**, puis **redémarrer les serveurs** ([Version history](https://create.roblox.com/docs/projects/version-history)).
  **[sûr]**
- **Serveurs en cours** : sans redémarrage, les serveurs de l'ancienne version continuent ; les joueurs passent à la nouvelle quand
  ces serveurs se vident. Le redémarrage (option « outdated ») téléporte tous les joueurs d'un même serveur vers un même serveur neuf
  ([Update games](https://create.roblox.com/docs/projects/update-games)). **[sûr]**
- **Ce qui est restauré** : la place seulement. Pas les DataStores, ni les gamepasses ni les produits, ni les réglages de l'univers,
  ni les valeurs ConfigService. **[supposé : la doc parle de « versions de la place » sans lister ; logique du stockage]** Conséquence :
  un retour arrière du code n'annule pas une migration de sauvegarde déjà écrite ; les interrupteurs ConfigService (« Feature_* »)
  restent l'outil le plus rapide pour couper une fonction.
- **Durée de conservation** : **non écrite** dans la doc (vérifié le 12/12). Des versions inaccessibles et des historiques noyés sous
  les sauvegardes automatiques du Team Create sont signalés par des développeurs. **[sûr : absence ; supposé : le reste]** Donc :
  nommer chaque version publiée (« PROD + date ») pour la retrouver par la recherche (redesign du 27/02/2026).

---

## 5. Packages pour les magasins `STORE_*` et des écrans d'UI

**Ce que dit la doc** ([Packages](https://create.roblox.com/docs/projects/assets/packages)) **[sûr sauf mention]**

- Un package = un objet ou une branche (parent + enfants) : un modèle `STORE_*` ou un `ScreenGui` conviennent. La doc parle de
  racines `GuiObject` (propriété `Enabled` d'une racine d'UI), donc l'UI est prévue.
- **Propriétaire = le groupe**, à choisir à la création : **aucun transfert possible** ensuite.
- **Mise à jour automatique à l'ouverture de la place dans Studio** (pas en jeu, pas dans les serveurs en ligne). **« Update All »
  enregistre les places choisies mais ne les publie pas.** Une copie modifiée ne se met plus à jour.
- Entre univers : il faut que le jeu soit éditable par vous ou par un groupe dont vous avez le bon rôle ; partage par UniverseId dans
  le Creator Dashboard si besoin. DEV et PROD appartiennent au même groupe : a priori rien à faire **[supposé]**.
- **Ne compte pas comme modification** : nom, position et rotation de la racine, `Enabled` d'une racine d'UI. On peut donc poser un
  même magasin à plusieurs endroits sans casser la mise à jour.
- **Attributs** de la racine = « configurations » : valeurs propres à chaque copie, gardées aux mises à jour (affichées en gras
  italique). Bon point pour `Zone`, `PlotIndex`, etc. posés sur la racine.
- **Tags** : « Tags added to the root of a package will count as configuration » ; un tag ajouté à l'intérieur compte comme une
  modification (staff tnavarts, 11/05/2023, [annonce](https://devforum.roblox.com/t/packages-upgrade-package-configurations/2334306)).
  Les tags et attributs des enfants voyagent avec le contenu publié **[supposé, à prouver en E5]**. Bug signalé : un changement
  d'attribut seul peut ne pas marquer le package comme modifié
  ([fil](https://devforum.roblox.com/t/custom-attributes-do-not-mark-a-package-as-updated-despite-being-serialized-with-the-package-upon-other-changes/2064185),
  ancien, état inconnu).
- **Scripts autorisés** dans un package (en lecture seule tant qu'on ne déverrouille pas). Chez nous, la règle reste : aucun script
  dans un modèle ou dans l'UI (sauf `FX_*` dans le décor unique) ; donc pas de script dans un package `STORE_*` ou d'UI.
- Package imbriqué : publier l'enfant avant le parent ; mise à jour auto seulement sur le parent. **Ne jamais supprimer ni déplacer
  le `PackageLink`.**
- Publier une place : une copie modifiée part telle quelle, il n'est pas nécessaire de publier le package avant.
- Script Sync : un package peut être synchronisé, mais le `PackageLink` n'est pas écrit sur le disque
  ([Script Sync](https://create.roblox.com/docs/scripting/sync)) : jamais de package dans les 4 dossiers de code.
- Historique du package : onglet Versions, restauration, comparaison (aperçu, propriétés, scripts).

**Pièges connus (DevForum)**

- **Packages marqués « modifiés » sans raison quand ils contiennent des textures** (propriété `TexturePackContent`), synchro
  qui peut figer Studio ; signalé le 12/08/2026, staff (jemkart50 le 19/08, PraedythTimelost le 03/09/2026) ; toujours signalé le
  30/10/2026 ([fil](https://devforum.roblox.com/t/broken-packages-in-studio/4806746)). **[sûr pour les messages, non résolu]**
  Nos magasins ont des matières et des `SurfaceAppearance` : risque direct.
- Mise à jour entre places : « Cannot Update Packages Across Places – Error While Processing Packet », 16/04/2026 (fil non lu en
  entier) ; anciens cas de « Update All » bloqué ou « Did not update … due to modifications ». **[sûr pour l'existence des fils]**
- Package d'un **compte perso** dans un jeu du groupe : échec de mise à jour
  ([fil](https://devforum.roblox.com/t/updating-user-owned-packages-in-a-group-game-fails-with-ambigious-error/3603500)) →
  toujours créer au nom du groupe.

**Recommandation**

1. **Commencer** par **un seul écran d'UI** indépendant et peu changeant (par ex. un petit `UI_*` sans image lourde), puis **un
   seul magasin** déjà fini (le plus simple), tous deux au nom du groupe, dans la place d'essai (§ 6, E5). Mesurer : tags,
   attributs, `SurfaceAppearance`, mise à jour à l'ouverture, faux « modifié ».
2. **Éviter** : la map entière en package (51 000 objets) ; l'UI entière ; les packages imbriqués ; tout package contenant du code
   ou synchronisé ; tags posés à l'intérieur d'un package après coup (= modification) ; les packages de compte perso ; compter sur
   « Update All » pour publier (il n'enregistre que).
3. Ne pas en faire une condition de la publication : les packages ne publient rien tout seuls ; la PROD doit toujours être
   ouverte et publiée depuis Studio. Leur intérêt : seul ce que Clément a **publié** entre dans le package.

---

## 6. Protocole d'essai (place expérimentale privée du groupe, à créer plus tard avec l'accord de Cantin)

**Préparation (une fois)**

- **XP-SRC** : univers privé du groupe, Team Create allumé, une place. Contient : un petit morceau de map (un magasin `STORE_*`
  avec tags, attributs, union, `SurfaceAppearance`), un `ScreenGui`, 3 animations, 3 sons, 3 meshes, 3 images récents du groupe
  (dont **un asset neuf** importé le jour même), un dossier `ServerStorage/_ESSAI` (le « brouillon »).
- Script Sync de XP-SRC branché sur un **dossier jetable** (copie de `src/` dans le dossier temporaire de Claude), **jamais** sur le
  dépôt.
- **XP-CIBLE** : 2e univers privé du groupe, Team Create **coupé**, une place.
- Personne n'écrit de DataStore réel : les deux univers sont neufs (leurs DataStores sont vides et à part).

| # | Geste | Qui | Ce qu'on mesure | Réussite si… |
| --- | --- | --- | --- | --- |
| E0 | Relever les droits (rôle « Dev » : Edit / Publish experiences ; permissions par jeu sur XP-CIBLE et PROD) | Clément (Creator Hub), Cantin note | Cases cochées | Cantin a « Publish » sur XP-CIBLE (et sur la PROD) |
| E1 | Dans XP-SRC : Claude lit l'arbre (MCP, lecture) | Claude | Comptes d'objets par service ; liste des scripts (chemin, classe, `RunContext`, longueur, empreinte) ; `InstanceFileSyncService:GetAllInstances()` ; `PlaceId`, `GameId`, `PlaceVersion`, `NetworkClient`, `LocalPlayer` | Relevé de référence enregistré |
| E2 | Dans XP-SRC (Team Create) : **File > Publish As** → XP-CIBLE → Overwrite | Cantin | Message de Studio ; quelle fenêtre reste ouverte ; durée ; nouvelle version dans l'historique de XP-CIBLE | XP-SRC reste ouverte, collaborateurs toujours là ; XP-CIBLE a une nouvelle version |
| E2b | Claude ouvre XP-CIBLE en lecture (ou Cantin l'ouvre) et refait le relevé E1 | Claude | Écarts d'objets et de scripts ; tags et attributs ; `PackageLink` | Mêmes comptes, mêmes empreintes de scripts, aucun lien Script Sync dans XP-CIBLE |
| E3 | **Secours** : dans XP-SRC, Ctrl + Alt + S (note « essai »), Window > Version History > ⋮ > Open Local Copy | Cantin | La fenêtre s'ouvre ? Délai ? Libellés exacts des menus en français | Une 2e fenêtre s'ouvre |
| E3b | Garde-fous G1 à G7 sur la copie, **puis** les mêmes contrôles sur XP-SRC (qui doivent, eux, refuser) | Claude | Valeurs réelles de `PlaceId`, `GameId`, `PlaceVersion`, `NetworkClient`, `LocalPlayer`, `GetAllInstances` dans les deux fenêtres | Copie : tout vert ; XP-SRC : au moins G1, G2, G5 rouges. Sinon on corrige la liste des garde-fous |
| E3c | Dans la copie : supprimer `_ESSAI` et le témoin G7 | Claude | XP-SRC (autre fenêtre) : `_ESSAI` toujours là ; dossier jetable de Script Sync : empreinte des fichiers inchangée | Rien n'a bougé dans XP-SRC ni sur le disque |
| E3d | Dans la copie : Publish As → XP-CIBLE ; observer la fenêtre ensuite ; fermer sans enregistrer | Cantin | La fenêtre bascule-t-elle sur XP-CIBLE ? | Publication réussie ; on note le comportement pour la procédure |
| E4 | Rejoindre XP-CIBLE **en ligne** (pas seulement Studio) : jouer 2 min, F9 | Cantin (Clément en 2e compte si possible) | Erreurs « Failed to load animation », « not authorized », sons muets, meshes ou images absents ; l'asset neuf | Aucun échec de chargement, asset neuf compris |
| E5 | **Package** : dans XP-SRC, faire du `ScreenGui` puis du `STORE_*` des packages au nom du groupe ; les insérer dans XP-CIBLE ; poser un attribut `Zone` différent sur la copie de XP-CIBLE ; modifier le package dans XP-SRC et publier une version | Clément (création), Cantin (ouverture de XP-CIBLE), Claude (relevé) | Mise à jour à l'ouverture de XP-CIBLE ; tags et attributs internes ; valeur `Zone` de la copie gardée ; faux « modifié » au simple fait d'ouvrir (bug textures) ; serveur en ligne inchangé tant que XP-CIBLE n'est pas republiée | Mise à jour faite, `Zone` gardé, aucun faux « modifié », serveur en ligne inchangé avant republication |
| E6 | **Retour arrière** : XP-CIBLE a v1 puis v2 ; Creator Hub > Configurations > Places > Version History > Restore v1 ; vérifier qu'en ligne c'est toujours v2 ; ouvrir XP-CIBLE dans Studio, publier ; Server management > Restart Servers (« outdated ») | Cantin ; Claude relit l'arbre | Durée totale ; version en ligne avant et après publication ; joueur téléporté | v1 en ligne après publication + redémarrage ; procédure chronométrée |
| E7 | Droits : refaire E3 et E6 avec le compte de Cantin, et ouvrir l'historique de XP-SRC avec un rôle sans « Publish » si un tel compte existe | Cantin, Clément | Refus ou réussite | On sait qui peut faire le secours et le retour arrière |
| E8 | **Depuis le vrai DEV** (seulement si E2 à E4 sont verts) : DEV > Publish As → XP-CIBLE ; relevé E2b contre `main` et contre le DEV | Cantin, Claude (lecture) | Comme E2 et E2b ; Clément peut rester connecté | DEV inchangé, XP-CIBLE = DEV, scripts = `main` |
| E9 | Nettoyage de l'essai : XP-SRC et XP-CIBLE passées en privé ou archivées ; le dossier jetable de Script Sync supprimé | Cantin | — | Rien ne reste branché |

Résultats à écrire dans la liaison (nouvelle ligne L-, tests T- pour ce qui demande un humain).

---

## 7. Open Cloud et Lune (vérification rapide)

- La doc **actuelle** (mise à jour le 11/12/2026) dit toujours : « The place publishing API doesn't update certain instance types »,
  avec `EditableImage`, `EditableMesh`, `PartOperation`, `SurfaceAppearance` et `BaseWrap` : « publish from Studio after modifying
  them » ; et « Group-owned API keys can't be granted the publish permission »
  ([Place publishing](https://create.roblox.com/docs/cloud/guides/usage-place-publishing)). **[sûr]**
- La page « file-based workflows » (11/12/2026) recommande des environnements séparés (un **jeu par environnement**, même groupe :
  dev perso, dev partagé, assets en packages, stable, production) et cite l'API de publication pour la CI ; elle avertit que deux
  places d'un même jeu **partagent les DataStores** ([File-based workflows](https://create.roblox.com/docs/projects/file-based-workflows)).
  **[sûr]** → l'Atelier, place de l'univers DEV, partage les DataStores du DEV : sans conséquence tant qu'il n'a pas de code.
- Lune : non revérifié (hors champ demandé).

---

## 8. Sources (consultées le 12/12/2026)

Doc Roblox (toutes `last_updated` 11/12/2026) :
- https://create.roblox.com/docs/projects/version-history
- https://create.roblox.com/docs/scripting/sync
- https://create.roblox.com/docs/reference/engine/classes/InstanceFileSyncService et https://create.roblox.com/docs/reference/engine/enums/InstanceFileSyncStatus
- https://create.roblox.com/docs/reference/engine/classes/DataModel
- https://create.roblox.com/docs/production/publishing/publish-games-and-places
- https://create.roblox.com/docs/projects/update-games
- https://create.roblox.com/docs/projects/groups
- https://create.roblox.com/docs/projects/assets/privacy
- https://create.roblox.com/docs/projects/assets/packages
- https://create.roblox.com/docs/studio/team-create
- https://create.roblox.com/docs/projects/file-based-workflows
- https://create.roblox.com/docs/cloud/guides/usage-place-publishing

DevForum :
- Publish As et Team Create, staff 23/02/2024 : https://devforum.roblox.com/t/new-publish-to-roblox-as-behavior-reverts-changes/2849226
- Univers → univers, bug 13/03 → corrigé 01/04/2026 : https://devforum.roblox.com/t/unable-to-publish-one-universe-to-another-universe/4525352
- Publish As « Save Failed », mars-avril 2026 : https://devforum.roblox.com/t/publishing-to-roblox-as-fails-most-of-the-time/4548084
- Cible en Team Create, corrigé 19/11/2020 : https://devforum.roblox.com/t/publishing-to-a-team-create-place-from-another-place-will-always-silently-fail-to-publish/609734
- Historique des versions redessiné, 27/02 et 06/03/2026 : https://devforum.roblox.com/t/redesigned-place-version-history-in-studio/4451086
- Anciennes versions pour les éditeurs du groupe, corrigé 27/01/2026 : https://devforum.roblox.com/t/version-history-doesnt-work-on-places-shared-with-me/3574697
- Open Local Copy sans effet, ouvert 21/07/2026 : https://devforum.roblox.com/t/open-local-copy-does-nothing-in-roblox-studio/4749388
- Script Sync en bêta publique, 12/11/2025 : https://devforum.roblox.com/t/studio-script-sync-now-in-beta/4065468
- Détecter le Team Create (communauté, 2019) : https://devforum.roblox.com/t/how-do-i-get-if-studio-is-in-teamcreate-and-the-userid-of-the-user-thats-in-teamcreate/227406
- Animations et sons du groupe entre univers, 18/11/2025 → corrigé (staff 19/05/2026) : https://devforum.roblox.com/t/group-animations-no-longer-automatically-accessible-across-group-experiences-causing-critical-production-failures/4079089
- Partage étendu des assets, 07/05/2025 : https://devforum.roblox.com/t/expanded-sharing-for-assets/3641687
- Droits par jeu, 30/05/2025 : https://devforum.roblox.com/t/grant-publish-access-to-specific-experiences-and-more/3670862
- Rôles unifiés, 09/09/2026 : https://devforum.roblox.com/t/live-unified-roles-permissions-for-communities-and-creator-hub/4861700
- Configurations de packages (tags, attributs), staff 11/05/2023 : https://devforum.roblox.com/t/packages-upgrade-package-configurations/2334306
- Packages « modifiés » à cause des textures, 12/08 → 30/10/2026, ouvert : https://devforum.roblox.com/t/broken-packages-in-studio/4806746
- Package de compte perso dans un jeu de groupe : https://devforum.roblox.com/t/updating-user-owned-packages-in-a-group-game-fails-with-ambigious-error/3603500

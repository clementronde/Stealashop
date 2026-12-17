# Publication de la version candidate du 17/12 : procédure et retour arrière

> **Mise à jour du 17/12 soir (Cantin : le DEV est la version candidate)** : plus de copie candidate avec une autre configuration. Ce qui suit vaut avec ces changements : « ce qui est publié » = commit de main + version publiée de la place DEV de référence (skill `interrupteurs-publication`, « Version de référence ») ; la copie de l'étape 3 se fait depuis la place DEV à cette version, seulement pour le nettoyage technique ; les étapes 3 à 7 et le retour arrière restent valables. La branche `candidate/1712` et la copie `Candidate-1712.rbxl` sont gardées pour mémoire (preuves, procédure), sans servir à publier.

Décision de publier : Cantin seul. Rien ne change en PROD (ni réglage, ni place) avant son oui explicite pour cette publication. Règles : CLAUDE.md « Tests et sortie », skill `interrupteurs-publication`, `docs/claude/chantier-fidelite/PROCEDURE-PROD.md` (étapes 6 et 7).

## Ce qui est publié

- **Scripts** : branche `candidate/1712` (main 2faccb0f + 106 interrupteurs `X = true`, liste `agents/sortie-1712/candidate-allumes.txt`). Toute correction se fait par un commit sur cette branche, puis la copie est remise à jour et revérifiée (contrôles 3 ci-dessous).
- **Place** : `C:\Users\ironi\Documents\Candidate-1712.rbxl` (copie locale du DEV du 17/12, boutique remise en v7), une fois validée par les deux Play de Cantin.

## Étapes

1. **Oui de Cantin** après ses deux Play (copie Studio, puis DEV publié sur téléphone).
2. **Révision des scripts** : fusion de `candidate/1712` dans main (`git merge --no-ff`, jamais de rebase), bancs ciblés, push. La révision R de main est celle de la PROD.
3. **Place à publier**, préparée par Claude par MCP en Edit sur une **nouvelle** copie `Publish-1712.rbxl` (la copie de Play reste intacte) :
   - retirer ce qui ne doit jamais partir : `ServerStorage/MapBackups` (contient la boutique v26 mise de côté), `ServerStorage/Previews`, les `ServerStorage/Assets/MapBackup_*`, tout objet dont le nom commence par `_` **partout, StarterGui et ReplicatedStorage compris** (`_INBOX_CLEMENT`, `_SANDBOX_IRONIX`, `_SHOWROOM_*`, `_PROTO_*`, `_PREVIEW_*`, `_BENCH_*`, `_APERCU_*`, `_TMP_*` : un ScreenGui de travail dans StarterGui partirait chez chaque joueur), `TestService`, `GuiAnimatorPlugin` et autres plugins rangés dans la place. Vérifié le 17/12 (`agents/sortie-1712/reference-d1-d7-copie.md`) : aucun code de `src/` ne lit ces éléments pour fonctionner ;
   - contrôles, tous obligatoires :
     - scripts des 4 dossiers = révision R (nombre de fichiers et octets identiques au disque ; `Config/Features` : même empreinte que le fichier de R) ;
     - aucun réglage de test : aucun attribut `…Test` ni `NightSkipTo`, `TruckSpawnNow`, `ArmoredVanNow` sur le Workspace ; pas d'attribut `AdminSimulateEnv` sur ServerScriptService ; ni `LaunchProfile` ni `Config/LaunchProfile` ; `DevPublishedPurchases`, `BubbleTrigger`, `AdminForceUnbox`, `TestPrep*` à `false` (ils ne valent que pour le DEV ou Studio) ;
     - écrans contre interrupteurs : `releve-place.luau` puis `bash tools/ironix/bancs/publication-paires-banc/verifier.sh --env prod --repo <R>` : 0 incohérence ;
     - aucun `Script` ni `LocalScript` hors des 4 dossiers du code, sauf les `FX_*` permis (CLAUDE.md).
4. **Play de contrôle d'une minute** de `Publish-1712.rbxl` (Cantin le lance) : sortie du ContractChecker sans ligne rouge, lue par Claude.
5. **Ligne préparée dans `docs/claude/publications.md`** avant de publier : cible · révision R · fichier · ContractChecker · **version PROD actuelle** (numéro relevé dans Creator Hub > PROD > Places > Version History, pour le retour arrière) · clés Configs de la PROD (relevé ci-dessous).
6. **Publication par Cantin** : Studio, `Publish-1712.rbxl` ouvert, File > Publish to Roblox As > l'expérience PROD > la place 121215476173365.
7. **Après** : version publiée confirmée (date `updated` du jeu PROD sur l'API publique games.roblox.com), ligne de publication complétée, une partie de contrôle de 2 min sur la PROD (Cantin), journaux d'erreurs lus.

## Retour arrière

- **Une fonction seule** : clé Configs `Feature_<Nom>` = `false` dans Creator Hub > PROD > Configs, publiée ; prise au prochain serveur (les 106 se coupent ainsi, vérifié par l'agent du tuto). Aucune republication.
- **Toute la version** : Creator Hub > PROD > Places > la place > Version History > restaurer le numéro noté à l'étape 5 (version du 13/12 au soir), puis redémarrer les serveurs ; côté dépôt, `git revert` de la fusion de l'étape 2 pour que main redevienne la PROD.

## Réglages propres au test local, jamais publiés

- La copie de Play n'a aucun réglage de test dans ses scripts : ses scripts sont ceux de la branche (contrôlé par empreinte). Studio hors ligne (PlaceId 0) prend de lui-même le profil PROD ; aucune valeur n'est forcée pour le test.
- Ce qui pourrait traîner dans la place (attributs de test, dossiers de travail, boutique v26 mise de côté) est retiré et contrôlé à l'étape 3, sur une copie distincte de celle du Play.
- Relevé des clés Configs de la PROD : par Open Cloud en lecture (`GET /creator-configs-public-api/v1/configs/universes/10774998269/repositories/InExperienceConfig`, droit `universe:read` à accorder dans Studio > Assistant > Settings > MCP Permissions), ou à la main dans Creator Hub > PROD > Configs.

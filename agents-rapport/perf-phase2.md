# Performances phase 2 (18/12 nuit) — base bb8d2d00

## Fait (Codé · Vérifié auto ; rien poussé)
- **Animations** : `src/shared/Anim/TrackCache.luau` (neuf) — une piste par Animator et par animation, rechargée si l'AnimationId change, libérée (Stop + Destroy) quand l'Animator quitte le jeu (objet détruit ou remplacé, réapparition). Branché dans `ItemLoopController` (plus de Destroy à l'arrêt ; libéré à `untrack`), `Reveal/Chest.luau` (Unbox_Open), `RewardsController` (cadeau). Interrupteur `AnimTrackCache = true` / `AnimTrackCacheDev = true` ; coupé = avant.
- `RevealController` (l.2050) et `WitnessCrowdController` (l.672) : **pas de fuite**, chaque scène / membre de foule clone un rig neuf détruit à la fin (au plus 2 pistes par rig). Non modifiés.
- **Diagnostic temporaire** : `client/Controllers/PerfDiagController.luau` + `server/Services/PerfDiagService.luau` + remote `PerfDiagReport` (texte ≤ 900, 1/s). `PerfDiag = false`, `PerfDiagDev = true` (DEV, TEST, LAB, Studio ; inerte en PROD). Agrégé côté client, résumé au plus toutes les 10 s (rien si rien à dire) et à la fin d'une poursuite ; une ligne `[PerfDiag]` dans la sortie du serveur : pauses (`GameplayPaused` : nombre, cumul, max ; vitesse, position, poursuite, échelle et `GetExtentsSize` de l'objet, boîte du perso pour les 4 premières), image moyenne / pire / > 50 ms, vitesse max, poursuite ; côté serveur Heartbeat pire / > 33 ms, détections de l'antitriche (type, en portant, retour), objet porté (ItemId, kg, mutation).
- Preuves : banc neuf `tools/ironix/bancs/perf2-banc` 30/0 (vrai TrackCache et vrai ItemLoopController sur faux objets : 10 retours = 1 piste allumé, 11 coupé ; nettoyage ; mutant rouge ; PerfDiag inerte en PROD) ; rouge sur la base. Bancs voisins `lot-i`, `cadeau` SUCCES. Typecheck A/B : aucune erreur ajoutée (ancien 28, nouveau 1, déjà là).
- À faire par le chef : inscrire `perf2` au lanceur (fichier des notes, hors dépôt) ; section 9.4 du doc partagé (remote `PerfDiagReport`, temporaire).

## Réponses (preuves)
1. **Hiérarchie** : modèle `CarryVisual` créé par le serveur, pièces non ancrées, sans collision / contact / requête, `Massless`, soudées (WeldConstraint) à la pièce d'accroche, elle-même soudée (`Weld`) à la tête, **rangé dans le personnage** (`CarryService.luau` l.499-507, 798-808, 879 `visual.model.Parent = character`), `ModelStreamingMode = Atomic` (l.765).
2. **Boîte du personnage** : oui. La doc Roblox (lue par MCP) : la ReplicationFocus est « le modèle du personnage local » et `PauseOutsideLoadedArea` met en pause « quand une partie de sa boîte englobante n'est pas chargée ». L'objet étant un descendant soudé du personnage, sa taille entre dans cette boîte ; échelle jusqu'à ×160 (`Config/Weight` l.289, 345), soit une boîte de centaines de studs pour `StreamingMinRadius = 64`.
3. **Dimensions physiques** : non pour la collision, la masse et les contacts (l.499-503) ; `ScaleTo` une seule fois à la création (l.748), jamais répété. Mais les pièces sont dans l'assemblage du personnage (soudure).
4. **Plus de pauses avec un géant** : très probable (point 2 : la boîte dépasse la zone chargée bien plus tôt, surtout à grande vitesse). À confirmer par le diagnostic (cas 3 contre 4).
5. **Antitriche à grande vitesse** : possible. Contrôle sur la position de la racine (`AntiCheatService.evaluate` l.403) ; détection Speed / Teleport / Fly = retour en arrière + objet rendu (`detect` l.531-569, `CarryService.ReportAnomaly`). Une pause de streaming fige le joueur, elle ne crée pas de saut ; une détection apparaîtra dans la ligne `[PerfDiag]` (« Teleport en portant retour »).
6. **Streaming DEV** (lu par MCP, place 131580149465482) : `StreamingEnabled`, `PauseOutsideLoadedArea`, Min 64, Target 512 ; aucun code ne change ces réglages ni `ReplicationFocus`. PROD = copie publiée du DEV : **supposé identique**, non lu (pas de place PROD ouverte).

## Correction proposée (non codée, si les cas 3/4 le confirment)
Sortir `CarryVisual` du personnage (dossier `Workspace/CarryVisuals`), en gardant la soudure à la tête. Gain attendu : la boîte du personnage redevient celle d'un R15. Inconnu : si le moteur prend la boîte du **modèle** ou de l'**assemblage** (soudure) ; dans le second cas, il faudrait un visuel suivi sans soudure (ancré, déplacé côté client), plus coûteux. Risques : code qui cherche l'objet dans le personnage (`CarryController`, halos, `MutationFxController`, `ItemLoopController` par tag : OK), nettoyage à la mort / au départ (aujourd'hui automatique avec le personnage), effets de Clément. À tester d'abord en Studio par une copie (cas 4 avant / après).

## Parcours de Cantin (DEV publié avec ce lot, ~8 min ; admin)
Préparation en une action : `GiveSpeed` jusqu'à la vitesse habituelle de poursuite (même valeur pour tous les cas). Trajet : `Teleport` zone 3, puis course jusqu'à sa boutique.
1. Sans objet, marche normale zone 3 → boutique.
2. Sans objet, même trajet à pleine vitesse.
3. `ForceNextUnbox Z1_CanetteDeSoda 1` → braquer en zone 1 ou 3, ouvrir, porter, poursuite → boutique.
4. `ForceNextUnbox Z1_CanetteDeSoda 10000` (×160) → même trajet, poursuite.
5. `ForceNextUnbox Z1_CanetteDeSoda 10000 Rainbow` → idem.
6. Géant (cas 4) puis `Teleport` en zone safe et trajet sans poursuite (ou poser la nuit : `StartEvent Day`).
Rien à chronométrer : dire « fini » ; je lis les lignes `[PerfDiag]` par MCP (DEV ou Studio).
Attention : la sortie d'un serveur DEV publié ne se lit pas par MCP (seulement F9 > Server). Pour une lecture par MCP, jouer le parcours en Play Studio sur la place DEV ; sinon copier les lignes `[PerfDiag]` de F9 > Server.

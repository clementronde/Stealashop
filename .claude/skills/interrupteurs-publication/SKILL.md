---
name: interrupteurs-publication
description: À utiliser quand on ajoute ou change un interrupteur de Config/Features, qu'on prépare une publication du jeu DEV, TEST ou PROD, ou qu'on range une fonction retirée dans la Réserve.
---

# Interrupteurs et publication

## Quand ne pas s'en servir

- Lire un interrupteur qui existe déjà : `LiveFeatures.On("X")`, rien de plus.
- Changer une valeur de `Config` (prix, durée) sans nouveau comportement : pas d'interrupteur.
- Côté Clément : jamais (pas de `src/`, pas de publication du code).

## Pièges

- `Features.luau` est en CRLF : `sed -i`, `awk` et `grep -v` le passent en LF (et le `grep` de Git Bash cache les `\r`). Outil Edit, ou `perl -pi -e 's/\r?\n/\r\n/'` pour remettre.
- Deux motifs de lecture coexistent (`LiveFeatures.On("X")` et l'ancien `X or (XDev and IsDev)`) : chercher les deux avant de dire qu'un interrupteur n'est jamais lu ; chaque ligne de `tools/ironix/orphelins.sh` se vérifie à la main.
- Les bancs et Studio hors ligne prennent les Ids PROD ; seuls DEV et TEST prennent `ProductIds.Dev` : un achat testé en banc ne dit rien des Ids DEV.

## L'essentiel

- **Jamais de publication PROD sans l'accord explicite de Cantin**, dans le chat, pour cette publication-là. Les autres jeux : seulement quand Cantin le demande. Le LAB, jamais (atelier de Clément).
- **DEV = version candidate** (Cantin 11/12, précisé le 17/12) : ce qui est allumé dans le DEV part en PROD ; ce qui n'est pas fini ou ne sort pas encore est coupé (Réserve) ou reste au LAB. Seules différences permises : identifiants des produits, sauvegardes, droits admin, outils de test (inertes hors DEV et Studio). Toute autre différence de jeu se nomme et se justifie.
- Cantin teste le DEV publié, sur PC et téléphone, une seule fois par fonction. Un contrôle à part (TEST, copie locale) seulement pour un risque précis d'achat, de sauvegarde, de droits ou de publication, limité à ce périmètre. Pas de copie candidate avec une autre configuration (essai du 17/12, branche `candidate/1712` gardée pour mémoire).
- **Décision C2** (24/11, précisée le 13/12) : en PROD, ce qui touche l'argent, les achats, les sauvegardes ou la première minute du joueur ne s'allume qu'après un test humain passé ; le reste après un banc vert et l'accord de Cantin. Tout ce qui est éteint doit pouvoir se rallumer sans republier.
- Les 4 jeux (PROD, DEV, LAB, TEST) et leurs Id sont dans CLAUDE.md, section « Les 4 jeux, sécurité et publication ».

## Ajouter un interrupteur

Un bloc **en fin de table** de `src/shared/Config/Features.luau` (outil Edit : fichier en CRLF) :

```lua
	-- L-NNN (qui, date) : ce que ça fait, où c'est lu (service, fonction). Lu à chaque <moment>.
	-- false = rien, comme avant.
	MaFonction = true,
	MaFonctionDev = true,
```

- **Valeur à la fusion** (Cantin, 17/12 tard : plus de différence entre DEV et PROD) : `X = true` et `XDev = true`. Exceptions : ce qui touche l'argent, les achats, les sauvegardes ou la première minute reste à `X = false`, `XDev = true` jusqu'à son test joué (C2) ; ce qui attend un visuel, une valeur ou un choix est à `false` partout, avec sa ligne dans la Réserve.
- Lecture dans le code neuf : `LiveFeatures.On("MaFonction")` (`X`, ou `XDev` dans le jeu DEV, valeur à chaud comprise). Le code ancien lit `X or (XDev and IsDev)` : ne pas le migrer en passant.
- Coupé = exactement le comportement d'avant ; éteint = inerte (ni minuteur, ni écriture de profil, ni achat ouvert). Le banc le prouve : passe allumée, passe coupée.
- À chaud (`LiveFeatures.Hot`, `/feature X on|off`) seulement après avoir vérifié que chaque lecture se fait au moment de l'action.
- Agent d'un lot : il n'ajoute que son bloc ; le chef règle les deux côtés de `Features` à la fusion (skill `lot-agents`).

Profil « V1 candidate » (`LaunchProfile`) : supprimé, ne pas le recréer (Cantin, 14/12). La soupape des achats du DEV publié s'appelle `DevPublishedPurchases` (clé `Feature_DevPublishedPurchases`).

## Retirer une fonction : la Réserve

Dans le même commit :
1. `X = false` et `XDev = false` ;
2. une ligne dans `docs/claude/RESERVE-prochaines-MAJ.md` : thème, interrupteurs, date et mots de Cantin, ce qui manque, tests.

Rallumer : la procédure est en tête de la Réserve. Quand Cantin demande « quoi faire pour la prochaine mise à jour », lui ressortir toute la liste.

## Version de référence d'une publication PROD (Cantin, 17/12)

1. **Référence** : commit de main (scripts) + **version publiée de la place DEV** (numéro de Version History) + réglages actifs (`X`, `XDev` ; clés Configs du DEV et de la PROD) ; notés dans la ligne préparée de `docs/claude/publications.md`.
2. **Compatibilité PROD** : clés Configs de la PROD (Creator Hub > PROD > Configs, ou Open Cloud si le droit existe) repliées dans le code ou reproduites dans le DEV (exemple : `Feature_UnboxCamera = false` en PROD depuis le 13/12) ; produits Robux neufs créés hors vente en PROD ; écrans de la place lus par un interrupteur allumé (`publication-paires-banc/verifier.sh`, 0 incohérence) ; outils de test inertes en PROD (`AdminForceUnbox`, `BubbleTrigger`, `FallbackSignal`, crochets `…Test` : garde DEV ou Studio).
3. **Gel** pendant les tests de Cantin : pas de nouvelle publication du DEV ; les agents travaillent en worktree, main peut avancer, mais rien n'atteint les serveurs DEV sans republication. Une republication nécessaire se dit, avec la liste des tests qu'elle touche ; seuls ceux-là se rejouent.
4. **Publication** : copie locale de la place DEV **à la version de référence** (seule copie permise : nettoyage technique, jamais pour tester), dossiers de travail et sauvegardes retirés, scripts contrôlés par empreinte contre le commit, Play d'une minute (ContractChecker), puis Cantin publie. Retour arrière : clé Configs `Feature_X = false` pour une fonction ; Version History de la PROD pour toute la version (numéro noté avant), `git revert` côté dépôt. Détail des contrôles : `docs/claude/notes/2026-12-17_publication-candidate.md` (étapes 3 à 7, retour arrière).

## Avant une publication (DEV, TEST ou PROD)

1. L'accord : la demande de Cantin ; pour la PROD, son oui explicite.
2. `bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh` : chaque nom listé est validé (banc vert et accord de Cantin ; T- passée si une fiche existe), rangé dans la Réserve, ou dit à Cantin comme resté au DEV seul. Relire aussi les fiches T- ouvertes : un interrupteur déjà à `true` n'est pas dans cette liste.
3. ContractChecker **sans ligne rouge** dans la sortie d'un Play sur la version à publier (le Play, c'est Cantin qui le lance ou l'autorise).
4. Offres Robux : créées hors vente, mises en vente seulement quand leur interrupteur s'allume. **Prix du code (`Config/Monetization`) = prix Roblox**, tarification régionale et gérée coupée. Recette Open Cloud : [references/prix-robux.md](references/prix-robux.md). Achat payé mais bloqué : [references/achat-bloque.md](references/achat-bloque.md).
5. TEST : achats Robux et badges coupés (`ProductIds.PurchasesDisabled`) ; une version TEST plus ancienne que DEV se dit.
6. Ligne de publication, écrite dans le compte rendu : `cible · révision des scripts (commit) · version de la place · ContractChecker · version publiée confirmée`.

Après la publication, le statut des fonctions passe à « En PROD » (skill `lot-agents`) ; code en PROD ne veut pas dire actif : seul `X = true` l'allume.

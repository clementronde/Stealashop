---
name: interrupteurs-publication
description: À utiliser quand on ajoute ou change un interrupteur de Config/Features, qu'on touche Config/LaunchProfile ou le profil V1 candidate, qu'on prépare une publication du jeu DEV, TEST ou PROD, ou qu'on range une fonction retirée dans la Réserve.
---

# Interrupteurs et publication

## Quand ne pas s'en servir

- Lire un interrupteur qui existe déjà : `LiveFeatures.On("X")`, rien de plus.
- Changer une valeur de `Config` (prix, durée) sans nouveau comportement : pas d'interrupteur, pas de profil.
- Côté Clément : jamais (pas de `src/`, pas de publication du code).

## Pièges

- `Features.luau` est en CRLF : `sed -i`, `awk` et `grep -v` le passent en LF (et le `grep` de Git Bash cache les `\r`). Outil Edit, ou `perl -pi -e 's/\r?\n/\r\n/'` pour remettre.
- Un pipe derrière `profil-lancement.pl --verifier` masque sa sortie 1 (« pas à jour ») : lire le code de retour, enchaîner par `&&`.
- Deux motifs de lecture coexistent (`LiveFeatures.On("X")` et l'ancien `X or (XDev and IsDev)`) : chercher les deux avant de dire qu'un interrupteur n'est jamais lu ; chaque ligne de `tools/ironix/orphelins.sh` se vérifie à la main.
- Les bancs et Studio hors ligne prennent les Ids PROD ; seuls DEV et TEST prennent `ProductIds.Dev` : un achat testé en banc ne dit rien des Ids DEV.

## L'essentiel

- **Jamais de publication PROD sans l'accord explicite de Cantin**, dans le chat, pour cette publication-là. Les autres jeux : seulement quand Cantin le demande. Le LAB, jamais (atelier de Clément).
- **DEV = PROD** (Cantin, 11/12) : ce qui est allumé dans le DEV part en PROD. Une fonction en test peut rester `XDev = true` ; avant chaque publication, elle est validée (`X = true`) ou rangée dans la Réserve (`XDev = false`).
- **Décision C2** (CLAUDE.md) : en PROD, seul ce qui a passé un test humain est allumé ; le reste est éteint et se rallume sans republier.
- Les 4 jeux (PROD, DEV, LAB, TEST) et leurs Id sont dans CLAUDE.md, section « Les 4 jeux, sécurité et publication ».

## Ajouter un interrupteur

Un bloc **en fin de table** de `src/shared/Config/Features.luau` (outil Edit : fichier en CRLF) :

```lua
	-- L-NNN (qui, date) : ce que ça fait, où c'est lu (service, fonction). Lu à chaque <moment>.
	-- Éteint en PROD (décision C2) ; false = rien, comme avant.
	MaFonction = false,
	-- L-NNN : la même chose allumée dans le jeu DEV (et TEST, LAB) seulement (Config/ProductIds.IsDev).
	MaFonctionDev = true,
```

- Lecture dans le code neuf : `LiveFeatures.On("MaFonction")` (`X`, ou `XDev` dans le jeu DEV, valeur à chaud comprise). Le code ancien lit `X or (XDev and IsDev)` : ne pas le migrer en passant.
- Coupé = exactement le comportement d'avant ; éteint = inerte (ni minuteur, ni écriture de profil, ni achat ouvert). Le banc le prouve : passe allumée, passe coupée.
- À chaud (`LiveFeatures.Hot`, `/feature X on|off`) seulement après avoir vérifié que chaque lecture se fait au moment de l'action.
- Agent d'un lot : il n'ajoute que son bloc et ne régénère pas `LaunchProfile` ; le chef le fait à la fusion (skill `lot-agents`).
- Une aide réservée au DEV ou à Studio (commande d'admin, tuto sauté) passe tout de suite en `exclu` dans le fichier d'exceptions, avec la phrase de Cantin du 10/12 comme source (modèle : `TutorialSkipInStudio`). Seule une soupape technique de séance est `outil`.

## LaunchProfile et V1 candidate

- Ne jamais écrire `Config/LaunchProfile.luau` à la main. Après tout changement de `Features` ou du fichier d'exceptions :
  `perl tools/ironix/profil-lancement.pl`, puis `perl tools/ironix/profil-lancement.pl --verifier` (sortie 1 = pas à jour). Règle et options : en-tête du script.
- Profil = **DEV moins les exclusions de Cantin** : statut `exclu` de `tools/ironix/profil-lancement.exceptions.tsv`, source « Cantin JJ/MM : ses mots ». Jamais d'exclusion sans ses mots.
- Cantin dit « V1 candidate » : dans Studio DEV, en Edit (`execute_luau`), `game.ServerScriptService:SetAttribute("LaunchProfile", "V1Candidate")`. Il dit « enlève » : la même chose avec `nil`. Le faire sans redemander, puis relire l'attribut. En Play, il ne compte qu'au prochain Play : le dire. Ne plus proposer le plugin.

## Retirer une fonction : la Réserve

Dans le même commit :
1. `X = false` et `XDev = false` ;
2. une ligne `exclu` dans le fichier d'exceptions (mots de Cantin) ;
3. une ligne dans `docs/claude/RESERVE-prochaines-MAJ.md` : thème, interrupteurs, date et mots de Cantin, ce qui manque, tests ;
4. `profil-lancement.pl`, puis `--verifier`.

Rallumer : la procédure est en tête de la Réserve. Quand Cantin demande « quoi faire pour la prochaine mise à jour », lui ressortir toute la liste.

## Avant une publication (DEV, TEST ou PROD)

1. L'accord : la demande de Cantin ; pour la PROD, son oui explicite.
2. `bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh` : chaque nom listé est validé (T- passé) ou rangé dans la Réserve. Sortie 0 avant de dire « tu peux publier ».
3. `perl tools/ironix/profil-lancement.pl --verifier` : à jour.
4. ContractChecker **sans ligne rouge** dans la sortie d'un Play sur la version à publier (le Play, c'est Cantin qui le lance ou l'autorise).
5. Offres Robux : créées hors vente, mises en vente seulement quand leur interrupteur s'allume. **Prix du code (`Config/Monetization`) = prix Roblox**, tarification régionale et gérée coupée. Recette Open Cloud : [references/prix-robux.md](references/prix-robux.md).
6. TEST : achats Robux et badges coupés (`ProductIds.PurchasesDisabled`) ; une version TEST plus ancienne que DEV se dit.
7. Ligne de publication, écrite dans le compte rendu : `cible · révision des scripts (commit) · version de la place · ContractChecker · version publiée confirmée`.

Après la publication, le statut des fonctions passe à « En PROD » (skill `lot-agents`) ; code en PROD ne veut pas dire actif : seul `X = true` l'allume.

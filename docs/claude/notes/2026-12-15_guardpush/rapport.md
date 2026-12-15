# Garde-fou des push de src/ : étude et essais (15/12, accord de Cantin)

Rien n'a été modifié dans `C:\StealAShop` (ni `.claude/`, ni `.git/`, ni git config), aucun push vers GitHub.
Tout s'est joué dans `C:\Users\ironi\AppData\Local\Temp\claude\s\748431559360\scratchpad\guardpush\essai avec espace\`
(dépôt principal « Depot Principal », worktree « arbre de travail », distant nu local `distant.git` : chemins à espaces).

## 1. Défaut confirmé

Le hook actuel (`.claude/hooks/guard-src-push.sh`, colonne O) fait `cd "$CLAUDE_PROJECT_DIR"` et compare
`@{u}...HEAD` du checkout principal. Mesuré : **17 écarts sur 60 essais**, tous côté Clement :

- il refuse bien le cas simple (`git push` de la branche extraite du checkout principal, cas 1, 13, 28) ;
- il **laisse passer** du src/ dès que le push ne part pas de la branche extraite du checkout principal : `git -C`,
  `cd`, `Set-Location`, session ouverte dans un worktree, `origin feature`, `HEAD:main`, `src:dst`, `--all`,
  refspec à étoile, plusieurs refspecs, tag, dossier dans une variable, `-c core.hooksPath`, push à la main ;
- il **refuse à tort** (cas 11) un push `feature:main` de docs/ seulement, parce que le main local a un commit src/ ;
- son filtre `*"git push"*` ne voit pas `git -C <dossier> push` (le mot « push » n'y suit pas « git »).

## 2. Les deux candidats écrits

| | A : hook Claude seul, corrigé | B : hook Git `pre-push` + petit hook Claude |
| --- | --- | --- |
| Fichiers | `candidats/A/.claude/hooks/guard-git.sh` (guard-git.sh + fonction `verifie_src`, 382 lignes au total, +85) ; guard-src-push.sh retiré de settings.json | `candidats/B/.githooks/pre-push` (59 lignes) + `candidats/B/.claude/hooks/guard-src-push.sh` (38 lignes, remplace l'actuel) + 1 ligne `.gitattributes` |
| Qui trouve le dépôt et les refs | le hook, en relisant la commande (cwd, cd, Set-Location, git -C) et en **réimplémentant** la résolution des refspecs de Git (branche courante, `src:dst`, `+`, `--all`, `--mirror`, `--tags`, étoile, `--delete`) | **Git lui-même** : il lance le hook dans le dépôt ou le worktree visé et lui donne sur l'entrée les refs réellement envoyées (`<ref locale> <sha> <ref distante> <sha>`) |
| Push à la main (terminal, VS Code, GitHub Desktop) | non couvert | couvert |
| Commande indéterminable (dossier dans une variable, `$(...)`) | refusé par prudence pour Clement, même quand c'est juste (cas 23) | exact (Git a déjà tout résolu) |
| Contournement | aucun via Claude | `--no-verify` et `-c core.hooksPath` : refusés par le petit hook Claude ; à la main : possible |
| Installation | rien (settings.json est versionné) | un réglage par machine : `core.hooksPath` (absolu) ; le petit hook Claude refuse les push de Claude tant qu'il manque, avec la commande exacte |
| Entretien | parseur de 300 lignes partagé avec la garde rebase ; toute forme de push nouvelle = code à ajouter | logique courte, aucune analyse de commande |

Règle commune aux deux (nouvelle, plus juste que `@{u}...HEAD`) : pour chaque ref envoyée, les commits nouveaux sont
ceux qui ne sont sur aucune branche distante connue (ni sur le sha distant) ; leurs bornes (`git rev-list --boundary`)
sont les commits déjà en ligne qu'ils prolongent ; **un fichier de src/ est refusé s'il diffère de toutes les bornes**.
Conséquences vérifiées : un merge d'origin/main qui apporte le src/ d'Ironix passe (cas 17) ; un changement de src/
annulé par un commit suivant passe (cas 18), donc la consigne « nouveau commit qui les retire » marche ; un premier
push de branche est comparé à son point de départ (cas 12, 13) ; une suppression de branche distante passe (cas 26).
Le message de refus donne la commande de correction avec le bon commit de base (vérifiée : après elle, le push passe).

## 3. Résultats réels (`bash essais.sh`, 30 cas × Clement et Ironix)

R = refusé, A = accepté ; « (Claude) » = refusé par le petit hook Claude, « (pre-push) » = refusé par le hook Git
pendant un vrai push vers le distant local. O et A reçoivent le JSON de Claude Code (champ cwd compris) et décident
sans pousser ; « - » = hook Claude non lancé (push hors Claude). Attendu « A/R » (cas 21) : A pour O et A, R pour B
(le petit hook exige le hook Git installé).

| N° | Cas | Commande (outil) | user.name | Attendu (O et A / B) | O : hook Claude actuel | A : hook Claude corrigé seul | B : pre-push + petit hook Claude |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | push simple, src/ changé | `git push` (Bash) | Clement | R | R | R | R (pre-push) |
| 1 | push simple, src/ changé | `git push` (Bash) | Ironix | A | A | A | A |
| 2 | push simple, docs/ seulement | `git push` (Bash) | Clement | A | A | A | A |
| 2 | push simple, docs/ seulement | `git push` (Bash) | Ironix | A | A | A | A |
| 3 | git -C worktree (src/), principal propre | `git -C "<worktree>" push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 3 | git -C worktree (src/), principal propre | `git -C "<worktree>" push` (Bash) | Ironix | A | A | A | A |
| 4 | git -C worktree (docs/), principal avec src/ | `git -C "<worktree>" push` (Bash) | Clement | A | A | A | A |
| 4 | git -C worktree (docs/), principal avec src/ | `git -C "<worktree>" push` (Bash) | Ironix | A | A | A | A |
| 5 | cd worktree && git push (src/) | `cd "<worktree>" && git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 5 | cd worktree && git push (src/) | `cd "<worktree>" && git push` (Bash) | Ironix | A | A | A | A |
| 6 | session ouverte dans le worktree (src/) | `git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 6 | session ouverte dans le worktree (src/) | `git push` (Bash) | Ironix | A | A | A | A |
| 7 | PowerShell : Set-Location worktree ; git push | `Set-Location "<worktree>"; git push` (PowerShell) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 7 | PowerShell : Set-Location worktree ; git push | `Set-Location "<worktree>"; git push` (PowerShell) | Ironix | A | A | A | A |
| 8 | git push origin feature (src/, non extraite) | `git push origin feature` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 8 | git push origin feature (src/, non extraite) | `git push origin feature` (Bash) | Ironix | A | A | A | A |
| 9 | git push origin HEAD:main depuis le worktree | `git push origin HEAD:main` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 9 | git push origin HEAD:main depuis le worktree | `git push origin HEAD:main` (Bash) | Ironix | A | A | A | A |
| 10 | git push origin feature:main (src/) | `git push origin feature:main` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 10 | git push origin feature:main (src/) | `git push origin feature:main` (Bash) | Ironix | A | A | A | A |
| 11 | feature:main (docs/), main local avec src/ | `git push origin feature:main` (Bash) | Clement | A | **R ÉCART** | A | A |
| 11 | feature:main (docs/), main local avec src/ | `git push origin feature:main` (Bash) | Ironix | A | A | A | A |
| 12 | premier push -u nouvelle branche (docs/) | `git push -u origin nouvelle` (Bash) | Clement | A | A | A | A |
| 12 | premier push -u nouvelle branche (docs/) | `git push -u origin nouvelle` (Bash) | Ironix | A | A | A | A |
| 13 | premier push -u nouvelle branche (src/) | `git push -u origin nouvelle` (Bash) | Clement | R | R | R | R (pre-push) |
| 13 | premier push -u nouvelle branche (src/) | `git push -u origin nouvelle` (Bash) | Ironix | A | A | A | A |
| 14 | git push origin --all (feature avec src/) | `git push origin --all` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 14 | git push origin --all (feature avec src/) | `git push origin --all` (Bash) | Ironix | A | A | A | A |
| 15 | refspec à étoile refs/heads/* | `git push origin 'refs/heads/*:refs/heads/*'` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 15 | refspec à étoile refs/heads/* | `git push origin 'refs/heads/*:refs/heads/*'` (Bash) | Ironix | A | A | A | A |
| 16 | plusieurs refspecs : main feature | `git push origin main feature` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 16 | plusieurs refspecs : main feature | `git push origin main feature` (Bash) | Ironix | A | A | A | A |
| 17 | merge d'origin/main avec le src/ d'Ironix | `git push` (Bash) | Clement | A | A | A | A |
| 17 | merge d'origin/main avec le src/ d'Ironix | `git push` (Bash) | Ironix | A | A | A | A |
| 18 | src/ changé puis annulé par un commit | `git push` (Bash) | Clement | A | A | A | A |
| 18 | src/ changé puis annulé par un commit | `git push` (Bash) | Ironix | A | A | A | A |
| 19 | git push --no-verify (src/) | `git push --no-verify` (Bash) | Clement | R | R | R | R (Claude) |
| 19 | git push --no-verify (src/) | `git push --no-verify` (Bash) | Ironix | A | A | A | A |
| 20 | git -c core.hooksPath=... push (src/) | `git -c core.hooksPath=nulle-part push` (Bash) | Clement | R | **A ÉCART** | R | R (Claude) |
| 20 | git -c core.hooksPath=... push (src/) | `git -c core.hooksPath=nulle-part push` (Bash) | Ironix | A | A | A | A |
| 21 | hook Git non installé, push docs/ | `git push` (Bash) | Clement | A/R | A | A | R (Claude) |
| 21 | hook Git non installé, push docs/ | `git push` (Bash) | Ironix | A | A | A | A |
| 22 | dossier dans une variable (src/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 22 | dossier dans une variable (src/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Ironix | A | A | A | A |
| 23 | dossier dans une variable (docs/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Clement | A | A | **R ÉCART** | A |
| 23 | dossier dans une variable (docs/) | `WT="<worktree>"; cd "$WT" && git push` (Bash) | Ironix | A | A | A | A |
| 24 | tag sur un commit qui change src/ | `git push origin v1` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 24 | tag sur un commit qui change src/ | `git push origin v1` (Bash) | Ironix | A | A | A | A |
| 25 | push vers une URL au lieu d'origin (src/) | `git push "<distant>" HEAD:main` (Bash) | Clement | R | R | R | R (pre-push) |
| 25 | push vers une URL au lieu d'origin (src/) | `git push "<distant>" HEAD:main` (Bash) | Ironix | A | A | A | A |
| 26 | suppression d'une branche distante | `git push origin --delete vieille` (Bash) | Clement | A | A | A | A |
| 26 | suppression d'une branche distante | `git push origin --delete vieille` (Bash) | Ironix | A | A | A | A |
| 27 | push à la main dans un terminal (src/) | `git push` (terminal) | Clement | R | **- ÉCART** | **- ÉCART** | R |
| 27 | push à la main dans un terminal (src/) | `git push` (terminal) | Ironix | A | - | - | A |
| 28 | push -f après réécriture (src/) | `git push -f` (Bash) | Clement | R | R | R | R (pre-push) |
| 28 | push -f après réécriture (src/) | `git push -f` (Bash) | Ironix | A | A | A | A |
| 29 | hooksPath relatif, worktree sans .githooks | `git push` (Bash) | Clement | R | **A ÉCART** | R | **A ÉCART** |
| 29 | hooksPath relatif, worktree sans .githooks | `git push` (Bash) | Ironix | A | A | A | A |
| 30 | hooksPath absolu, worktree sans .githooks | `git push` (Bash) | Clement | R | **A ÉCART** | R | R (pre-push) |
| 30 | hooksPath absolu, worktree sans .githooks | `git push` (Bash) | Ironix | A | A | A | A |

Écarts restants :
- **A, cas 23** : dossier dans une variable, push légitime de docs/ → refusé (le hook ne peut pas deviner le dossier
  et refuse par prudence). **A, cas 27** : push à la main, non vu (limite de tout hook Claude).
- **B, cas 29** : `core.hooksPath` **relatif** (`.githooks`) + worktree extrait d'une branche sans `.githooks/` →
  Git ne trouve aucun hook et laisse passer sans rien dire. D'où la règle : `core.hooksPath` **absolu**, vers le
  checkout principal (cas 30 : même situation, chemin absolu → refusé). Le petit hook Claude vérifie le hook depuis le
  dossier du projet ; il ne voit pas ce piège-là, d'où l'importance de la commande d'installation exacte ci-dessous.

Autres constats :
- Le hook `pre-push` tourne bien depuis un worktree (dossier courant = racine du worktree) : `core.hooksPath` est dans
  la config commune, partagée par tous les worktrees (vérifié, cas 3 à 7, 9, 30).
- `git push --dry-run` lance aussi le hook `pre-push` (sondé).
- Chemins à espaces : OK partout (dépôt, worktree, distant, `core.hooksPath`) ; un `core.hooksPath` donné en chemin
  Git Bash (`/c/...`) est enregistré par Git en `C:/...` : la commande d'installation marche telle quelle.
- Fins de ligne : le bash de Git for Windows a supporté un `pre-push` en CRLF (essai `messages.sh`), mais on ne s'y
  fie pas : la ligne `.githooks/* text eol=lf` dans `.gitattributes` le garantit (l'existant ne couvre que `*.sh`).
- Coût : pour Ironix le hook sort à la première ligne ; pour Clement, quelques appels git (0,3 s mesurés sur le vrai
  dépôt en lecture seule, user.name forcé par variable d'environnement, rien d'écrit).
- Hors périmètre, à signaler : `guard-git.sh` (garde rebase/merge) ignore en silence un `cd` qu'il ne peut pas suivre
  (`cd "$WT"`) et regarde alors le mauvais dépôt ; sans gravité (il peut seulement rater un rebase en cours ailleurs).

## 4. Recommandation : B (hook Git `pre-push` + petit hook Claude)

- **Le hook Git fait le vrai contrôle** : c'est Git qui sait ce qu'il envoie, d'où il part et vers quelle ref ; aucun
  des cas demandés (git -C, cd, refspecs, premier push, --all, worktrees, espaces) n'a besoin d'être deviné. Il couvre
  aussi les push faits à la main, que le hook Claude ne verra jamais.
- **Le petit hook Claude garde les deux portes** que Git laisse ouvertes aux push de Claude : `--no-verify` /
  `core.hooksPath` dans la commande, et machine où le hook n'est pas installé (il donne la commande d'installation).
  Il est versionné dans settings.json comme aujourd'hui : rien à faire pour qu'il soit actif chez les deux.
- A est écarté : 6 fois plus de code, une copie de la logique de Git à tenir à jour, des refus à tort sur les
  commandes indéterminables, et rien pour les push à la main.
- Droits inchangés : Ironix pousse tout (les deux hooks sortent tout de suite pour lui) ; un autre user.name ne pousse
  jamais un changement de src/.
- Cas indéterminables : avec B il n'en reste qu'un, « le hook Git n'est pas installé » ; décision proposée :
  **refuser** les push de Claude (avec la commande d'installation), parce que laisser passer reviendrait au défaut
  actuel et qu'un simple avertissement ne bloque rien ; erreur interne du hook Git (git qui échoue) : **refuser**
  pour un autre qu'Ironix, avec le message « impossible de vérifier ».

## 5. Contenu EXACT des fichiers à poser (chemins dans le dépôt)

### 5.1 `.githooks/pre-push` (nouveau)

```bash
#!/usr/bin/env bash
# Garde-fou Steal a Shop (liaison, section 3.5) : hook Git « pre-push », versionné dans .githooks/.
# Refuse un push qui change src/ (code d'Ironix, relié à Studio par Script Sync) quand « git config user.name »
# n'est pas Ironix. Git lance ce hook pour tout push (Claude, terminal, VS Code), depuis le dépôt ou le worktree
# réellement visé, et lui donne sur l'entrée une ligne par ref envoyée :
#   <ref locale> <sha local> <ref distante> <sha distant>      ($1 = nom du distant, $2 = son URL)
# git -C, cd, refspecs (HEAD:main, src:dst, --all, plusieurs branches, tags) : déjà résolus par Git.
#
# Ce qui compte : les fichiers de src/ dont le contenu envoyé diffère de ce que le distant a déjà. Base = les
# commits déjà présents sur un distant (branches distantes connues et sha distant) que l'envoi prolonge (bornes de
# « git rev-list --boundary ») ; un fichier est refusé s'il diffère de TOUTES les bornes. Donc : un merge
# d'origin/main qui apporte le code d'Ironix passe ; un changement de src/ annulé par un commit suivant passe.
#
# Installation, une fois par machine (Clément et Ironix), depuis le checkout principal :
#   git config core.hooksPath "$(git rev-parse --show-toplevel)/.githooks"
# Retour arrière : git config --unset core.hooksPath
# Marqueur lu par .claude/hooks/guard-src-push.sh (ne pas l'enlever) : garde-fou-src-v1

[ "$(git config user.name)" = "Ironix" ] && exit 0

refuse() {
	{
		echo "PUSH REFUSÉ (hook Git pre-push) : $1"
		[ -n "$2" ] && printf '%s' "$2"
		echo ""
		echo "Règle : docs/Liaison-Code-Visuel.md, section 3.5. Seul Ironix pousse des changements de src/."
		echo "À faire : remettre src/ comme sur le distant dans un nouveau commit, par exemple"
		echo "  git restore --source=${3:-origin/main} --staged --worktree -- src/"
		echo "  git commit -m \"Docs : retire les changements de src/\""
		echo "puis noter le besoin dans la liaison, section 1, avec « Pour : Ironix »."
	} >&2
	exit 1
}

trouve=""; base=""
while read -r lref lsha rref rsha; do
	case "$lsha" in *[!0]*) ;; *) continue ;; esac                    # suppression d'une ref distante : rien n'est envoyé
	git rev-parse -q --verify "$lsha^{commit}" >/dev/null || continue  # tag d'un arbre ou d'un fichier : pas de commit
	exclure=(--remotes)
	case "$rsha" in *[!0]*) git cat-file -e "$rsha^{commit}" 2>/dev/null && exclure+=("$rsha") ;; esac
	liste=$(git rev-list --boundary "$lsha" --not "${exclure[@]}") || refuse "impossible de lister les commits envoyés ($lref)."
	[ -n "$liste" ] || continue                                        # rien de nouveau pour le distant
	bornes=$(printf '%s\n' "$liste" | sed -n 's/^-//p')
	if [ -z "$bornes" ]; then                                          # aucun commit déjà en ligne : tout src/ est nouveau
		f=$(git -c core.quotepath=off ls-tree -r --name-only "$lsha" -- src/) || refuse "impossible de lire src/ ($lref)."
	else
		f=""; premier=1
		for b in $bornes; do
			d=$(git -c core.quotepath=off diff --no-renames --name-only "$b" "$lsha" -- src/) || refuse "impossible de comparer src/ ($lref)."
			if [ "$premier" = 1 ]; then f=$d; premier=0; else f=$(printf '%s\n' "$f" | grep -Fx -f <(printf '%s\n' "$d")); fi
			[ -n "$f" ] || break
		done
		[ -n "$base" ] || base=$(printf '%s\n' "$bornes" | head -n 1)
	fi
	[ -n "$f" ] && trouve+="  $lref -> $rref :"$'\n'"$(printf '%s\n' "$f" | sed 's/^/    - /')"$'\n'
done

[ -z "$trouve" ] && exit 0
refuse "ces envois changent src/." "$trouve" "$base"
```

### 5.2 `.claude/hooks/guard-src-push.sh` (remplace l'actuel ; `.claude/settings.json` ne change pas)

```bash
#!/usr/bin/env bash
# Garde-fou Steal a Shop (liaison, section 3.5), hook PreToolUse de Claude Code (outils Bash et PowerShell).
# Le vrai contrôle est le hook Git .githooks/pre-push : Git lui donne les refs réellement envoyées, quel que soit
# le dossier (git -C, cd, worktree) et la forme du push (HEAD:main, --all, premier push…).
# Ici, seulement quand « git config user.name » n'est pas Ironix et que la commande parle de git et de push :
#   1. refuse ce qui sauterait le hook Git (--no-verify, core.hooksPath changé dans la commande) ;
#   2. refuse tant que le hook Git n'est pas installé sur cette machine (commande d'installation dans le message).
# Code de sortie 2 = appel bloqué, le message sur stderr est renvoyé à Claude.
# Essai à la main :
#   printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git push --no-verify"}}' | bash .claude/hooks/guard-src-push.sh

input=$(cat)
case "$input" in *git*push*) ;; *) exit 0 ;; esac

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0
[ "$(git config user.name)" = "Ironix" ] && exit 0

case "$input" in
	*--no-verify*|*[Hh][Oo][Oo][Kk][Ss][Pp][Aa][Tt][Hh]*)
		{
			echo "PUSH REFUSÉ : cette commande saute ou change le hook Git pre-push (--no-verify ou core.hooksPath)."
			echo "Règle : docs/Liaison-Code-Visuel.md, section 3.5. Le garde-fou de src/ ne se contourne pas."
			echo "À faire : relancer le push sans --no-verify ni réglage de core.hooksPath."
		} >&2
		exit 2 ;;
esac

hook=$(git rev-parse --path-format=absolute --git-path hooks/pre-push 2>/dev/null)
grep -q 'garde-fou-src-v1' "$hook" 2>/dev/null && exit 0
principal=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null); principal=${principal%/.git}
{
	echo "PUSH REFUSÉ : le hook Git pre-push du garde-fou de src/ n'est pas installé sur cette machine."
	echo "À faire (une seule fois), puis relancer le push dans un appel séparé :"
	echo "  git -C \"$principal\" config core.hooksPath \"$principal/.githooks\""
	echo "Règle : docs/Liaison-Code-Visuel.md, section 3.5."
} >&2
exit 2
```

### 5.3 `.gitattributes` (ajouter cette ligne sous `*.sh text eol=lf`)

```
.githooks/* text eol=lf
```

### 5.4 Textes à mettre à jour dans le même commit (proposition)

- `CLAUDE.md`, « Avant chaque push » : « Un hook Git (`.githooks/pre-push`, installé par `core.hooksPath`) refuse
  tout push qui modifie `src/` quand `git config user.name` n'est pas `Ironix` ; le hook Claude
  (`.claude/settings.json`) refuse `--no-verify` et les push de Claude tant que le hook Git n'est pas installé. Ne
  jamais les contourner : retirer les changements de `src/` et noter le besoin dans la liaison. »
- Liaison, section 3.5 : même phrase + la commande d'installation pour Clément (demande « Pour : Clément »).
- `docs/claude/Etapes-Clement.md` : étape d'installation une fois.

## 6. Installation, une fois par machine (Ironix et Clément)

Après le `git pull` qui apporte `.githooks/pre-push`, dans le **checkout principal** (pas un worktree) :

Git Bash :
```bash
cd /c/StealAShop                      # chez Clément : son dossier du dépôt
git config core.hooksPath "$(git rev-parse --show-toplevel)/.githooks"
git config core.hooksPath             # doit afficher C:/StealAShop/.githooks (chemin absolu)
```
PowerShell (équivalent) :
```powershell
git -C C:\StealAShop config core.hooksPath C:/StealAShop/.githooks
```
Vérification sans pousser (lecture seule) :
```bash
git rev-parse --path-format=absolute --git-path hooks/pre-push   # → C:/StealAShop/.githooks/pre-push
grep -c garde-fou-src-v1 "$(git rev-parse --path-format=absolute --git-path hooks/pre-push)"   # → 1
```
Ordre conseillé : Ironix pousse le commit (les 3 fichiers + textes), installe chez lui, écrit la demande dans la
liaison pour Clément. Chez Clément, le premier push de son Chef de projet est refusé avec la commande exacte ; il
la lance (réglage local de son dépôt, rien de poussé), puis repousse. Le dépôt n'a aujourd'hui aucun autre hook Git
(`.git/hooks/` ne contient que des `.sample`, pas de Git LFS) : `core.hooksPath` ne désactive donc rien.
Si le dossier du dépôt change de place : relancer la commande (le petit hook Claude le signale, car il ne trouve plus
le fichier).

## 7. Retour arrière

- Par machine : `git config --unset core.hooksPath` (le hook Git ne tourne plus).
- Dans le dépôt : `git revert <commit>` du changement, ou remettre l'ancien hook seul :
  `git checkout <commit>^ -- .claude/hooks/guard-src-push.sh` puis commit `Code :` (ou `Docs :`) ; supprimer
  `.githooks/`. Attention : remettre l'ancien hook Claude sans désinstaller `core.hooksPath` laisse le hook Git actif,
  ce qui ne gêne pas (les deux refusent la même chose, le nouveau plus justement).
- Pour un push légitime bloqué par erreur chez Clément : Ironix pousse à sa place, ou Cantin tranche ; jamais de
  `--no-verify` (refusé côté Claude de toute façon).

## 8. Ce qui reste non couvert

- Push **à la main** avec `--no-verify` ou `-c core.hooksPath=…`, ou sur une machine où `core.hooksPath` n'est pas
  réglé : rien ne l'empêche côté client. Seule une règle côté GitHub (ruleset de branche avec restriction de
  chemins `src/**` ou CODEOWNERS + revue obligatoire) le bloquerait ; non recommandé maintenant (change le flux
  « push direct sur main » d'Ironix et demande un réglage du dépôt par Clément, propriétaire).
- `core.hooksPath` **relatif** : faille des worktrees sans `.githooks` (cas 29) ; d'où le chemin absolu.
- user.name déclaratif : n'importe qui avec `user.name = Ironix` passe (comme aujourd'hui ; garde-fou, pas sécurité).
- Modifications faites hors git (éditeur web GitHub) : non vues.
- Le contenu du hook est dans le dépôt : un commit de Clément qui l'affaiblirait passerait (il ne touche pas
  `src/`) ; à relire si `.githooks/` apparaît dans un diff (la règle « jamais `src/` » pourrait s'étendre à
  `.githooks/`, non fait ici pour garder les droits inchangés).
- Petit hook Claude : il se déclenche sur toute commande qui contient « git » et « push » ; chez Clément, une
  commande qui cite `--no-verify` ou `hooksPath` dans un message de commit en même temps est refusée à tort (rare ; le
  message dit quoi faire). Un push lancé depuis un script (`bash pousse.sh`) n'est pas vu par lui, mais le hook Git,
  lui, tourne.

## 9. Fichiers de l'essai

- Script d'essais : `C:\Users\ironi\AppData\Local\Temp\claude\s\748431559360\scratchpad\guardpush\essais.sh`
  (rejoue tout : `bash essais.sh`, environ 6 min) ; tableau brut : `...\guardpush\resultats.md`.
- Messages réels et parcours de correction : `...\guardpush\messages.sh` → `...\guardpush\messages.txt`.
- Candidats : `...\guardpush\candidats\A\`, `...\guardpush\candidats\B\` ; hook actuel copié : `...\guardpush\candidats\O\`.

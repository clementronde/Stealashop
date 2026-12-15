# Changements du dossier `.claude` à poser depuis la session principale (accord de Cantin du 15/12 au soir)

La session secondaire du chef ne peut pas écrire dans `.claude` (refus de l'app, non contourné). À poser par la session principale, ou par Cantin, dans cet ordre. Le point 3 (garde des push de Clément) attend l'étude en cours : il sera ajouté ici quand elle sera faite.

## 1. `worktree.baseRef: "head"` (validé définitivement)

Fichier : `C:\StealAShop\.claude\settings.local.json` (local à la machine d'Ironix : listé dans `.git/info/exclude`, jamais poussé ; le PC de Clément a son propre fichier, il n'est donc pas touché).

1. Sauvegarde : `cp .claude/settings.local.json .claude/settings.local.json.avant-baseref`
2. Contenu à obtenir (le fichier actuel n'a que `enabledPlugins` ; on garde tout et on ajoute seulement `worktree`) :

```json
{
  "enabledPlugins": {
    "claude-bughunter@elementalsouls": false
  },
  "worktree": {
    "baseRef": "head"
  }
}
```

3. Validité du JSON : `py -I -c "import json; json.load(open('.claude/settings.local.json', encoding='utf-8')); print('JSON valide')"`
4. Vérification réelle (session neuve ou après redémarrage de l'app, le réglage est lu au démarrage) : faire un commit local non poussé (par exemple une note dans `docs/claude/notes/`), puis lancer un sous-agent avec l'outil Agent et `isolation: "worktree"` qui rend seulement `git rev-parse HEAD`. Attendu : le HEAD local du chef (avec le commit non poussé), pas `origin/main`. Essai fait dans un clone jetable le 15/12 : concluant (`2026-12-15_essais-natifs.md`, § 1).
5. Retour arrière : `mv .claude/settings.local.json.avant-baseref .claude/settings.local.json`.

## 2. `.claude/skills/lot-agents/SKILL.md` et son gabarit de brief

### 2.1 Section « Pièges » de `SKILL.md`

Remplacer la ligne :

> - Un worktree d'agent peut partir d'`origin/main` et non de la branche de fusion : sans le champ Base vérifié, il manque les fusions locales non poussées.

par ces deux lignes :

> - Depuis le 15/12 (`worktree.baseRef: "head"`, Cantin) : un worktree d'agent part du HEAD du chef au lancement. Ce qui n'est pas commité ne suit pas : commiter avant de lancer tout ce que l'agent doit voir. Le champ Base reste vérifié par l'agent (`git rev-parse HEAD`) ; une base différente l'arrête.
> - Un agent en worktree reste dans son worktree (449 commandes refusées du 01 au 15/12) : chemins relatifs, jamais `cd C:/StealAShop`, `git -C C:/StealAShop` ni `--repo C:/StealAShop` ; bancs : `bancs.sh lancer --repo "$(git rev-parse --show-toplevel)"`. Mesure : `py -I tools/ironix/mesure-refus-worktree.py <depuis>`.

### 2.2 Champs du brief dans `SKILL.md` (bloc de code, ligne « Base : »)

Remplacer :

> Base : <commit>. Vérifie `git rev-parse HEAD` avant tout ; s'il diffère, arrête-toi et dis-le.

par :

> Base : <commit>. Vérifie `git rev-parse HEAD` avant tout ; s'il diffère, arrête-toi et dis-le.
> Dossier : reste dans ton worktree (chemins relatifs ; bancs : `--repo "$(git rev-parse --show-toplevel)"` ; jamais `C:/StealAShop`).

### 2.3 `.claude/skills/lot-agents/references/gabarit-brief.md`, section « Base »

Après la phrase « Lance d'abord `git rev-parse HEAD` … (« base différente »). », ajouter :

> Ce qui n'est pas commité chez le chef ne suit pas dans ton worktree. Reste dans ton worktree : chemins relatifs, jamais `cd C:/StealAShop`, `git -C C:/StealAShop` ni `--repo C:/StealAShop` (refusés) ; bancs : `bancs.sh lancer --repo "$(git rev-parse --show-toplevel)"`.

Retour arrière du point 2 : `git checkout -- .claude/skills/lot-agents/` avant commit, ou `git revert` du commit `Docs :` qui les pose.

**Mesure de l'effet** : `py -I tools/ironix/mesure-refus-worktree.py 2026-12-10` (lecture seule des transcripts). Avant la consigne : 83 refus le 10/12, 43 le 11, 18 le 12, 25 le 13, 12 le 14, 7 le 15 (la consigne était déjà dans les briefs du chef depuis le soir du 15). À relancer après quelques jours de travail.

## 3. Garde des push de Clément (étude faite le 15/12, à valider par Cantin avant de poser)

Rapport complet, 60 essais dans un dépôt jetable avec un dépôt distant local, contenu exact des fichiers : `docs/claude/notes/2026-12-15_guardpush/` (`rapport.md`, `resultats.md`, `essais.sh` qui rejoue tous les cas en 6 min environ).

**Constat** : le hook actuel se trompe dans 17 essais sur 60, tous côté Clément. Il laisse passer du `src/` avec `git -C`, `cd`/`Set-Location`, depuis un worktree, avec `origin feature`, `HEAD:main`, `src:dst`, `--all`, plusieurs refspecs, un tag, ou un push à la main ; il refuse à tort un `feature:main` qui ne touche que `docs/` ; son filtre ne voit même pas `git -C <dossier> push`.

**Recommandé : version B** = hook Git natif `pre-push` (Git lui donne les branches réellement envoyées, depuis le dépôt ou le worktree visé : tous les cas demandés couverts, chemins avec espaces et push à la main compris) + petit hook Claude qui refuse `--no-verify` et `core.hooksPath` dans la commande, et refuse les push de Claude tant que le hook Git n'est pas installé (en donnant la commande). Droits inchangés : le hook sort tout de suite pour `user.name = Ironix`. Règle plus juste qu'aujourd'hui : un fichier de `src/` est refusé seulement s'il diffère de tous les commits déjà en ligne que le push prolonge (un merge d'origin/main qui apporte le code d'Ironix passe ; un changement de `src/` annulé par un commit suivant passe).

À poser (en un commit) :
1. `.githooks/pre-push` (59 lignes) = `docs/claude/notes/2026-12-15_guardpush/candidat-B/.githooks/pre-push` ;
2. `.claude/hooks/guard-src-push.sh` (38 lignes, remplace l'actuel ; session principale) = `…/candidat-B/.claude/hooks/guard-src-push.sh` ; `.claude/settings.json` ne change pas ;
3. une ligne `.githooks/* text eol=lf` dans `.gitattributes`.
Puis, **une fois par machine** (Ironix ET Clément), dans le checkout principal : `git config core.hooksPath "$(git rev-parse --show-toplevel)/.githooks"` (chemin absolu, partagé par tous les worktrees ; aucun autre hook Git n'existe, rien n'est désactivé).
Vérifier ensuite : `bash docs/claude/notes/2026-12-15_guardpush/essais.sh` (dépôt jetable).
**Retour arrière** : `git config --unset core.hooksPath` sur chaque machine, puis `git revert` du commit.
**Non couvert** : à la main, `--no-verify` ou une machine non réglée (seule une règle côté GitHub le bloquerait, non recommandée maintenant) ; `user.name` déclaratif (comme aujourd'hui) ; l'éditeur web de GitHub.
Hors sujet trouvé : `guard-git.sh` ignore sans le dire un `cd "$VAR"` qu'il ne peut pas suivre, et regarde alors le mauvais dépôt pour sa garde de rebase.

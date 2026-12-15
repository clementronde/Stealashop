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

## 3. `.claude/hooks/guard-src-push.sh` (garde des push de Clément)

Étude en cours (dépôt jetable, dépôt distant local, aucun push réel) : `git -C`, `cd` dans la commande, branches nommées, premier push sans branche distante, plusieurs branches, worktrees, chemins avec espaces, cas indéterminés, et intérêt d'un hook Git natif `pre-push`. La version à poser, ses essais et son retour arrière seront ajoutés ici. Ne rien changer à ce hook d'ici là.

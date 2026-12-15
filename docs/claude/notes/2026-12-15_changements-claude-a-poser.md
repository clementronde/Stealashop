# Changements du dossier `.claude` à poser (décisions de Cantin du 15/12 au soir)

Une session secondaire ne peut pas modifier le dossier `.claude` du projet (refus de l'app). À poser par Cantin, ou par la session principale du chef.

## 1. `worktree.baseRef: "head"` (validé définitivement par Cantin)

Remplacer tout le contenu de `C:\StealAShop\.claude\settings.local.json` (fichier local, ignoré par git, ne touche pas les sessions de Clément) par :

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

Effet mesuré (`2026-12-15_essais-natifs.md`, § 1) : un sous-agent en worktree part du HEAD local du chef au lancement, au lieu d'`origin/main`. Pris en compte au démarrage d'une session (relancer l'app ou ouvrir une session neuve pour être sûr).

## 2. `.claude/skills/lot-agents/SKILL.md`, section « Pièges »

Remplacer la ligne :

> - Un worktree d'agent peut partir d'`origin/main` et non de la branche de fusion : sans le champ Base vérifié, il manque les fusions locales non poussées.

par :

> - Depuis le 15/12 (`worktree.baseRef: "head"` dans `.claude/settings.local.json`, Cantin) : un worktree d'agent part du HEAD du chef au moment du lancement. Ce qui n'est pas commité ne suit pas : commiter avant de lancer tout ce que l'agent doit voir. Le champ Base reste vérifié par l'agent (`git rev-parse HEAD`) ; une base différente arrête l'agent.

Et, dans « Pièges », ajouter (mesure des agents du 15/12, première cause d'erreurs : 449 commandes refusées dans 210 agents) :

> - Un agent en worktree reste dans son worktree : chemins relatifs, jamais `cd C:/StealAShop`, `git -C C:/StealAShop` ni `--repo C:/StealAShop` (refusés par la garde des worktrees) ; bancs : `bancs.sh lancer --repo "$(git rev-parse --show-toplevel)"`.

## 3. `.claude/hooks/guard-src-push.sh` (problème trouvé par l'essai baseRef)

**Problème** : le hook fait `cd "${CLAUDE_PROJECT_DIR:-.}"` puis compare `@{u}...HEAD` dans le checkout principal, quel que soit le dossier d'où part le push. Un push lancé depuis un worktree (session de Clément en worktree, ou `git -C`) est donc jugé sur le mauvais dépôt : il peut laisser passer un push qui modifie `src/` (si le checkout principal est propre) ou refuser à tort. Sans effet pour Ironix (le hook sort tout de suite pour `user.name = Ironix`), mais c'est la garde de Clément.

**Correctif proposé** (même méthode que `guard-git.sh`, qui lit déjà le champ `cwd` de l'appel) : remplacer

```bash
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
```

par

```bash
# Dossier réellement visé : champ « cwd » de l'appel (dossier de la session ou du worktree), sinon le projet.
cwd=$(printf '%s' "$input" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1 | sed 's/\\\\/\//g')
cd "${cwd:-${CLAUDE_PROJECT_DIR:-.}}" 2>/dev/null || cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
```

Limite gardée volontairement simple : un `cd` ou `git -C` écrit DANS la commande n'est pas suivi (guard-git.sh le fait ; à reprendre de lui si besoin). Essai à faire après pose : depuis un worktree de test dont un commit touche `src/`, avec `user.name` autre qu'Ironix, `git push` doit être refusé ; le même depuis le checkout principal propre aussi.

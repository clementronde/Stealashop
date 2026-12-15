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

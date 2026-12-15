#!/usr/bin/env bash
# Essais du garde-fou des push (src/ réservé à Ironix). Rejoue chaque cas pour user.name Clement et Ironix avec :
#   O = hook Claude actuel (C:/StealAShop/.claude/hooks/guard-src-push.sh, copié dans candidats/O)
#   A = hook Claude seul, corrigé (candidats/A/.claude/hooks/guard-git.sh = guard-git.sh + verifie_src)
#   B = hook Git pre-push (candidats/B/.githooks/pre-push) + petit hook Claude (candidats/B/.claude/hooks/guard-src-push.sh)
# O et A reçoivent le JSON de Claude Code (ils décident sans pousser) ; B pousse pour de vrai vers un dépôt nu local.
# Tout se passe dans « essai avec espace/ » (dépôt principal, worktree et distant, chemins à espaces).
# Usage : bash essais.sh   → écrit resultats.md à côté.
set -u
S=$(cd "$(dirname "$0")" && pwd)
W="$S/essai avec espace"
O_HOOK="$S/candidats/O/guard-src-push.sh"
A_HOOK="$S/candidats/A/.claude/hooks/guard-git.sh"
B_HOOK="$S/candidats/B/.claude/hooks/guard-src-push.sh"
B_PREPUSH="$S/candidats/B/.githooks/pre-push"
P="$W/Depot Principal"; T="$W/arbre de travail"; D="$W/distant.git"; I="$W/clone ironix"
win() { cygpath -w "$1"; }
Pw=$(win "$P"); Tw=$(win "$T"); Dw=$(win "$D")
export GIT_TERMINAL_PROMPT=0

# Commit d'un fichier dans un dossier : c <dossier> <fichier>
c() { mkdir -p "$(dirname "$1/$2")"; echo "ligne $RANDOM" >> "$1/$2"; git -C "$1" add -- "$2" && git -C "$1" commit -qm "modifie $2"; }

prepare() { # $1 = user.name du test ; $2 = core.hooksPath : abs, rel ou aucun
	rm -rf "$W"; mkdir -p "$W"
	git init -q --bare -b main "$D"
	local G="$W/graine"
	git init -q -b main "$G"; git -C "$G" config user.name Ironix; git -C "$G" config user.email i@x
	mkdir -p "$G/src" "$G/docs" "$G/.githooks"
	echo 'return {}' > "$G/src/a.luau"; echo doc > "$G/docs/d.md"
	printf '*.sh text eol=lf\n.githooks/* text eol=lf\n' > "$G/.gitattributes"
	cp "$B_PREPUSH" "$G/.githooks/pre-push"
	git -C "$G" add -- src/a.luau docs/d.md .gitattributes .githooks/pre-push
	git -C "$G" commit -qm init
	git -C "$G" push -q "$D" main:main main:vieille
	git clone -q "$D" "$P"                                  # vraie extraction : fins de ligne selon .gitattributes
	git -C "$P" config user.name Ironix; git -C "$P" config user.email i@x
	git -C "$P" worktree add -q -b wt "$T" 2>/dev/null
	git -C "$T" push -q -u origin wt
	git -C "$P" config user.name "$1"
	case "$2" in
		abs) git -C "$P" config core.hooksPath "$P/.githooks" ;;
		rel) git -C "$P" config core.hooksPath .githooks ;;
	esac
}

json() { python -I -c 'import json,sys; print(json.dumps({"session_id":"essai","cwd":sys.argv[1],"hook_event_name":"PreToolUse","tool_name":sys.argv[2],"tool_input":{"command":sys.argv[3]}}))' "$(win "$1")" "$2" "$3"; }

# Résultat d'un hook Claude : R (refusé, code 2), A (accepté), E (autre erreur)
hook_claude() { local out code; out=$(CLAUDE_PROJECT_DIR="$P" bash "$1" <<< "$2" 2>&1 >/dev/null); code=$?
	case $code in 0) echo A ;; 2) echo R ;; *) echo "E$code" ;; esac; printf '%s' "$out" > "$W/.dernier"; }

# Lance vraiment la commande (B) ; R si un garde-fou a refusé, A si le push a réussi, E sinon.
execute() { local cwd=$1 outil=$2 cmd=$3 out code
	if [ "$outil" = PowerShell ]; then out=$(cd "$cwd" && powershell.exe -NoProfile -NonInteractive -Command "$cmd" 2>&1); code=$?
	else out=$(cd "$cwd" && bash -c "$cmd" 2>&1); code=$?; fi
	if [ $code = 0 ]; then echo A; elif printf '%s' "$out" | grep -q 'PUSH REFUS'; then echo R; else echo "E($(printf '%s' "$out" | tr '\n' ' ' | cut -c1-80))"; fi; }

lignes=()
montre() { local x=${1//"$Tw"/<worktree>}; printf '%s' "${x//"$Dw"/<distant>}"; }
cas() { # cas <n> <description> <attendu Clement> <hooksPath> <cwd> <outil Bash|PowerShell|terminal> <commande> <préparation...>
	local n=$1 desc=$2 attC=$3 hp=$4 cwd=$5 outil=$6 cmd=$7 prep=$8 u att o a bc b j
	for u in Clement Ironix; do
		prepare "$u" "$hp"
		( eval "$prep" ) >/dev/null 2>&1
		local cwdv; eval "cwdv=\"$cwd\""
		local cmdv; eval "cmdv=\"$cmd\""
		local attOA attB; [ "$u" = Ironix ] && attC2=A || attC2=$attC; attOA=${attC2%/*}; attB=${attC2#*/}
		if [ "$outil" = terminal ]; then
			o="-"; a="-"; b=$(execute "$cwdv" Bash "$cmdv")
		else
			j=$(json "$cwdv" "$outil" "$cmdv")
			o=$(hook_claude "$O_HOOK" "$j"); a=$(hook_claude "$A_HOOK" "$j")
			bc=$(hook_claude "$B_HOOK" "$j")
			if [ "$bc" = R ]; then b="R (Claude)"; else b=$(execute "$cwdv" "$outil" "$cmdv"); [ "$b" = R ] && b="R (pre-push)"; fi
		fi
		verdict() { local x=${1%% *}; [ "$x" = - ] && x=A; [ "$x" = "$2" ] && echo "$1" || echo "**$1 ÉCART**"; }
		lignes+=("| $n | $desc | \`$(montre "$cmdv")\` ($outil) | $u | $attC2 | $(verdict "$o" "$attOA") | $(verdict "$a" "$attOA") | $(verdict "$b" "$attB") |")
		printf '%s\n' "${lignes[-1]}"
	done
}

CF='git -C "$P" checkout -q -b feature && c "$P" src/f.luau && git -C "$P" checkout -q main'
CFD='git -C "$P" checkout -q -b feature && c "$P" docs/f.md && git -C "$P" checkout -q main'

cas 1  "push simple, src/ changé"                      R abs '$P' Bash 'git push' 'c "$P" src/a.luau'
cas 2  "push simple, docs/ seulement"                  A abs '$P' Bash 'git push' 'c "$P" docs/d.md'
cas 3  "git -C worktree (src/), principal propre"      R abs '$P' Bash 'git -C \"$Tw\" push' 'c "$T" src/b.luau'
cas 4  "git -C worktree (docs/), principal avec src/"  A abs '$P' Bash 'git -C \"$Tw\" push' 'c "$P" src/a.luau; c "$T" docs/e.md'
cas 5  "cd worktree && git push (src/)"                R abs '$P' Bash 'cd \"$Tw\" && git push' 'c "$T" src/b.luau'
cas 6  "session ouverte dans le worktree (src/)"       R abs '$T' Bash 'git push' 'c "$T" src/b.luau'
cas 7  "PowerShell : Set-Location worktree ; git push" R abs '$P' PowerShell 'Set-Location \"$Tw\"; git push' 'c "$T" src/b.luau'
cas 8  "git push origin feature (src/, non extraite)"  R abs '$P' Bash 'git push origin feature' "$CF"
cas 9  "git push origin HEAD:main depuis le worktree"  R abs '$T' Bash 'git push origin HEAD:main' 'c "$T" src/b.luau'
cas 10 "git push origin feature:main (src/)"           R abs '$P' Bash 'git push origin feature:main' "$CF"
cas 11 "feature:main (docs/), main local avec src/"    A abs '$P' Bash 'git push origin feature:main' "$CFD"'; c "$P" src/a.luau'
cas 12 "premier push -u nouvelle branche (docs/)"      A abs '$P' Bash 'git push -u origin nouvelle' 'git -C "$P" checkout -q -b nouvelle && c "$P" docs/n.md'
cas 13 "premier push -u nouvelle branche (src/)"       R abs '$P' Bash 'git push -u origin nouvelle' 'git -C "$P" checkout -q -b nouvelle && c "$P" src/n.luau'
cas 14 "git push origin --all (feature avec src/)"     R abs '$P' Bash 'git push origin --all' "$CF"'; c "$P" docs/d.md'
cas 15 "refspec à étoile refs/heads/*"                 R abs '$P' Bash "git push origin 'refs/heads/*:refs/heads/*'" "$CF"
cas 16 "plusieurs refspecs : main feature"             R abs '$P' Bash 'git push origin main feature' "$CF"'; c "$P" docs/d.md'
cas 17 "merge d'origin/main avec le src/ d'Ironix"     A abs '$P' Bash 'git push' 'git clone -q "$D" "$I" && git -C "$I" config user.name Ironix && git -C "$I" config user.email i@x && c "$I" src/a.luau && git -C "$I" push -q && c "$P" docs/d.md && git -C "$P" pull -q --no-rebase --no-edit'
cas 18 "src/ changé puis annulé par un commit"         A abs '$P' Bash 'git push' 'c "$P" src/a.luau && git -C "$P" revert --no-edit HEAD'
cas 19 "git push --no-verify (src/)"                   R abs '$P' Bash 'git push --no-verify' 'c "$P" src/a.luau'
cas 20 "git -c core.hooksPath=... push (src/)"         R abs '$P' Bash 'git -c core.hooksPath=nulle-part push' 'c "$P" src/a.luau'
cas 21 "hook Git non installé, push docs/"             A/R aucun '$P' Bash 'git push' 'c "$P" docs/d.md'
cas 22 "dossier dans une variable (src/)"              R abs '$P' Bash 'WT=\"$Tw\"; cd \"\$WT\" && git push' 'c "$T" src/b.luau'
cas 23 "dossier dans une variable (docs/)"             A abs '$P' Bash 'WT=\"$Tw\"; cd \"\$WT\" && git push' 'c "$T" docs/e.md'
cas 24 "tag sur un commit qui change src/"             R abs '$P' Bash 'git push origin v1' 'git -C "$P" checkout -q -b tmp && c "$P" src/t.luau && git -C "$P" tag v1 && git -C "$P" checkout -q main'
cas 25 "push vers une URL au lieu d'origin (src/)"     R abs '$P' Bash 'git push \"$Dw\" HEAD:main' 'c "$P" src/a.luau'
cas 26 "suppression d'une branche distante"            A abs '$P' Bash 'git push origin --delete vieille' ':'
cas 27 "push à la main dans un terminal (src/)"        R abs '$P' terminal 'git push' 'c "$P" src/a.luau'
cas 28 "push -f après réécriture (src/)"               R abs '$P' Bash 'git push -f' 'c "$P" src/a.luau && git -C "$P" commit -q --amend -m reecrit'
cas 29 "hooksPath relatif, worktree sans .githooks"    R rel '$T' Bash 'git push' 'git -C "$T" rm -q -r .githooks && git -C "$T" commit -qm sans-hooks && git -C "$T" push -q && c "$T" src/b.luau'
cas 30 "hooksPath absolu, worktree sans .githooks"     R abs '$T' Bash 'git push' 'git -C "$T" rm -q -r .githooks && git -C "$T" commit -qm sans-hooks && git -C "$T" push -q && c "$T" src/b.luau'

{
	echo "| N° | Cas | Commande (outil) | user.name | Attendu (O et A / B) | O : hook Claude actuel | A : hook Claude corrigé seul | B : pre-push + petit hook Claude |"
	echo "| --- | --- | --- | --- | --- | --- | --- | --- |"
	printf '%s\n' "${lignes[@]}"
} > "$S/resultats.md"
echo "Écrit : $S/resultats.md"

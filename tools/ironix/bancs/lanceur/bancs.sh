#!/usr/bin/env bash
# Outillage des bancs, 1re livraison (28/11) : plan d'un lancement extrait du lanceur ACTUEL, un dossier par lancement,
# un reçu par scénario. Verdicts (13/12, détail dans recu.pl) : SUCCES, DESACTIVE, ECHEC_JEU, ERREUR_BANC, ERREUR_INFRA,
# DELAI, INCOMPLET ; « lancer » et « etat » ne rendent 0 que si tout est SUCCES ou DESACTIVE (au moins un SUCCES).
# Code testé (13/12) : meta.txt, chaque reçu et le résumé notent l arbre git du contenu réel de src (modifications locales
# comprises) au début, celui de la fin, et « src_change_pendant » s ils diffèrent (le lancement n est alors jamais vert).
#   bash bancs.sh planifier [ids…]                  plan (sans luau ni jeton) ; sans id : toutes les entrées BANCS
#   bash bancs.sh lancer [--repo D] [--jobs N] ids…  lance ces scénarios, dossier .lancements-bancs/<date>-<commit>[-k]/
#   bash bancs.sh etat <dossier>                    résumé reconstruit depuis le seul dossier (ne modifie rien)
#   bash bancs.sh arreter <dossier>                 tue l'arbre de processus du lancement, ses luau.exe et ses jetons
#   bash bancs.sh arbre [dépôt]                     arbre git du contenu réel de src (modifications locales comprises)
#   bash bancs.sh historique <id>                   verdict, durée et motif de chaque lancement de <id>, instabilités
# Le lanceur lu : BANCS_LANCEUR (défaut : run-all-bancs.finale.sh des notes). Il n'est jamais modifié : sa préparation
# (tout ce qui précède sa boucle, BANCS et filtre ONLY compris) est extraite par extrait.pl et lue en « source ».
# Chaque banc tourne comme dans le lanceur : jeton.sh timeout <F104_DELAI, 600> bash <script> <argument>, même HOME
# (correctifs globaux), plus des cales bash, perl et sed dans PATH qui notent dans journaux/<id>.trace les scripts
# suivis et l'effet de chaque correctif sur les fichiers .luau (les fichiers ne sont pas changés par les cales).
# Pas de suite complète sans ids : « lancer » exige une sélection (« lancer --tout » pour tout, à ne faire qu'exprès).
set -u
b_bt="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Chemins par défaut retrouvés sur le PC courant (migration du 04/12) : aucun lecteur ni nom d'utilisateur écrit en dur.
# Dossier des notes de bancs : dans le profil Windows de l'utilisateur courant (%LOCALAPPDATA%), quel que soit le
# dossier Claude-Data du compte ; NOTES_BANCS=<dossier> pour forcer.
b_notes_defaut() {
	local base d
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { echo "$d"; return 0; }
	done
	echo "$base/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
}
b_lanceur="${BANCS_LANCEUR:-${NOTES_BANCS:-$(b_notes_defaut)}/run-all-bancs.finale.sh}"
# Dépôt principal (même lancé depuis un worktree) ; à défaut, la racine qui contient ce script (tools/ironix/bancs/lanceur).
b_depot_defaut="$(cd "$b_bt" && b_g="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" && [ -n "$b_g" ] && cd "$b_g/.." && pwd)" || b_depot_defaut="$(cd "$b_bt/../../../.." && pwd)"
b_racine="${BANCS_LANCEMENTS:-$b_depot_defaut/.lancements-bancs}"
b_jetons="${R1_JETONS_DIR:-$b_depot_defaut/.jetons-bancs}"
export R1_JETONS_DIR="$b_jetons" # r1-outils/jeton.sh prend ses jetons au même endroit que « arreter » les rend
b_die() { echo "bancs.sh : $*" >&2; exit 2; }
# b_arbre_src <dépôt> : arbre git du contenu RÉEL de src (modifications non commitées et fichiers non suivis compris),
# calculé dans une copie de l'index (celui du dépôt n'est pas touché). Égal à « git rev-parse <commit>:src » quand src
# est propre : c'est l'empreinte du code sur lequel les bancs tournent (13/12).
b_arbre_src() {
	local i a; i="$(mktemp)"
	cp "$(git -C "$1" rev-parse --path-format=absolute --git-path index 2>/dev/null)" "$i" 2>/dev/null
	a="$(GIT_INDEX_FILE="$i" git -C "$1" add -A -- src 2>/dev/null && GIT_INDEX_FILE="$i" git -C "$1" write-tree --prefix=src/ 2>/dev/null)"
	rm -f "$i"; echo "${a:-?}"
}

# b_preparer <dossier> <dépôt> <sélection> : lanceur.sh (copie), preparation.sh, globaux.tsv, entrees-*.txt, plan.*
b_preparer() {
	local d="$1" repo="$2" sel="$3" lh v
	[ -n "$d" ] && [ -d "$d" ] || b_die "dossier de préparation absent"
	[ -f "$b_lanceur" ] || b_die "lanceur introuvable : $b_lanceur"
	lh="$(cd "$(dirname "$b_lanceur")" && pwd)"
	cp "$b_lanceur" "$d/lanceur.sh"
	perl "$b_bt/extrait.pl" "$d/lanceur.sh" "$lh" "$d/globaux0.tsv" > "$d/preparation.sh" || return 3
	# La préparation du lanceur, lue dans un sous-shell sans sélection (toutes les entrées) puis avec (son filtre ONLY).
	(
		export TMPDIR="$d/tmp-plan"; mkdir -p "$TMPDIR"; ONLY=""
		source "$d/preparation.sh" "$repo" > "$d/preparation.out" 2>&1
		printf '%s\n' "${BANCS[@]}" > "$d/entrees-completes.txt"
		while IFS=$'\t' read -r v p; do
			[ -n "$v" ] || continue
			if [ -n "${!v:-}" ]; then printf '%s\t%s\tactif\n' "$v" "$p"; else printf '%s\t%s\tinactif\n' "$v" "$p"; fi
		done < "$d/globaux0.tsv" > "$d/globaux.tsv"
	) || return 3
	( export TMPDIR="$d/tmp-plan"; ONLY="$sel"; source "$d/preparation.sh" "$repo" >/dev/null 2>&1; printf '%s\n' "${BANCS[@]}" > "$d/entrees-retenues.txt" ) || return 3
	rm -rf "$d/tmp-plan" "$d/globaux0.tsv"
	[ -s "$d/entrees-completes.txt" ] || { echo "ERREUR_INFRA (préparation du plan) : tableau BANCS vide après lecture du lanceur" >&2; return 3; }
	perl "$b_bt/plan.pl" "$lh" "$d/entrees-completes.txt" "$d/entrees-retenues.txt" "$sel" "$d/globaux.tsv" "$d" || return 3
}

# b_descendants <pid…> : ces pids et tous leurs descendants (table des processus de Git Bash)
b_descendants() {
	ps -ef | awk -v racines="$*" 'NR > 1 { pp[$2] = $3; } END { n = split(racines, r, " "); for (i = 1; i <= n; i++) garde[r[i]] = 1; do { ch = 0; for (p in pp) if (!(p in garde) && (pp[p] in garde)) { garde[p] = 1; ch = 1 } } while (ch); for (p in garde) print p }'
}

# b_arreter <dossier> <pid à épargner ou ""> : arbre de processus du lancement, puis luau.exe du lancement, puis jetons
b_arreter() {
	local run="$1" epargne="$2" racines p w n=0 base
	base="$(basename "$run")"
	racines="$(sed -n 's/^pid: //p' "$run/meta.txt" 2>/dev/null) $(cat "$run/pids" 2>/dev/null | tr '\n' ' ')"
	mapfile -t tous < <(b_descendants $racines)
	for p in "${tous[@]}"; do
		[ "$p" = "$epargne" ] && continue
		w="$(cat "/proc/$p/winpid" 2>/dev/null)" || continue
		[ -n "$w" ] && taskkill //F //T //PID "$w" > /dev/null 2>&1 && n=$((n + 1))
	done
	# luau.exe dont la ligne de commande porte le dossier de CE lancement (fichiers assemblés sous son tmp/), jamais les autres.
	local tues
	tues="$(powershell.exe -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='luau.exe'\" | Where-Object { \$_.CommandLine -like '*lancements-bancs*$base*' } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force; \$_.ProcessId }" 2>/dev/null | tr -d '\r' | tr '\n' ' ')"
	# Jetons pris par un processus du lancement.
	local j jp rendus=""
	for j in "$b_jetons"/*; do
		[ -f "$j/pid" ] || continue
		jp="$(cat "$j/pid" 2>/dev/null)"
		for p in "${tous[@]}"; do if [ "$p" = "$jp" ] && [ "$p" != "$epargne" ]; then rm -rf "$j"; rendus+="$(basename "$j") "; fi; done
	done
	[ -z "$epargne" ] && [ -d "$run/tmp" ] && rm -rf "$run/tmp"
	# Arrêt à la main : la fin est écrite, le résumé dit « arrêté » (le lancement n est jamais vert).
	[ -z "$epargne" ] && [ ! -f "$run/fin.txt" ] && echo "arrêté par « arreter » le $(date '+%Y-%m-%d %H:%M:%S')" > "$run/fin.txt"
	echo "arrêt de $base : $n arbre(s) de processus tué(s) ; luau.exe du lancement tués : ${tues:-aucun} ; jetons rendus : ${rendus:-aucun}"
}

b_cmd="${1:-}"
shift || true
case "$b_cmd" in
planifier)
	b_tsv=0
	if [ "${1:-}" = "--tsv" ]; then b_tsv=1; shift; fi
	b_sel="$*"; [ -n "$b_sel" ] || b_sel="${ONLY:-}"
	b_d="$(mktemp -d)"
	[ -n "$b_d" ] && [ -d "$b_d" ] || b_die "mktemp"
	b_preparer "$b_d" "${BANCS_REPO:-$b_depot_defaut}" "$b_sel"; b_rc=$?
	if [ "$b_rc" = 0 ]; then if [ "$b_tsv" = 1 ]; then cat "$b_d/plan.tsv"; else cat "$b_d/plan.txt"; fi; fi
	rm -rf "$b_d"
	exit "$b_rc"
	;;
etat)
	[ -n "${1:-}" ] || b_die "etat <dossier du lancement>"
	exec perl "$b_bt/resume.pl" "$1"
	;;
arreter)
	[ -n "${1:-}" ] && [ -f "$1/meta.txt" ] || b_die "arreter <dossier du lancement>"
	b_arreter "$1" ""
	exit 0
	;;
historique)
	[ -n "${1:-}" ] || b_die "historique <id>"
	exec perl "$b_bt/historique.pl" "$b_racine" "$1"
	;;
arbre)
	b_arbre_src "${1:-$b_depot_defaut}"
	exit 0
	;;
lancer) ;;
*) sed -n '2,/^set -u$/{/^set -u$/!p}' "$0"; exit 2 ;;
esac

# ---- lancer ----
b_repo="$b_depot_defaut"; b_jobs=""; b_tout=0; b_ids=()
while [ $# -gt 0 ]; do
	case "$1" in
		--repo) b_repo="$2"; shift 2 ;;
		--jobs) b_jobs="$2"; shift 2 ;;
		--tout) b_tout=1; shift ;;
		*) b_ids+=("$1"); shift ;;
	esac
done
b_repo="$(cd "$b_repo" && pwd)" || b_die "dépôt introuvable"
[ -d "$b_repo/src" ] || b_die "pas de src dans $b_repo"
[ ${#b_ids[@]} -gt 0 ] || [ "$b_tout" = 1 ] || b_die "aucun id : donner les scénarios à lancer (ou --tout, exprès)"
b_sel="${b_ids[*]:-}"
b_sha="$(git -C "$b_repo" rev-parse HEAD 2>/dev/null || echo inconnu)"
b_sale="$(git -C "$b_repo" status --porcelain -- src 2>/dev/null | wc -l | tr -d ' ')"
b_arbre0="$(b_arbre_src "$b_repo")"
# Fin du lancement : arbre réel de src à la fin ; différent du début = des bancs ont pu tester un autre code.
b_note_fin_src() {
	local a; a="$(b_arbre_src "$b_repo")"
	echo "arbre_src_fin: $a" >> "$b_run/meta.txt"
	[ "$a" = "$b_arbre0" ] || echo "src_change_pendant: arbre src $b_arbre0 au début, $a à la fin (HEAD $(git -C "$b_repo" rev-parse --short HEAD 2>/dev/null), $(date '+%H:%M:%S')) : des bancs ont pu tester un autre code" >> "$b_run/meta.txt"
}
mkdir -p "$b_racine" || b_die "racine des lancements : $b_racine"
# Hors suivi git sans toucher au .gitignore du dépôt (en plus de la ligne /.lancements-bancs/ de .git/info/exclude).
[ -f "$b_racine/.gitignore" ] || printf '*\n' > "$b_racine/.gitignore"
b_base="$(date +%Y%m%d-%H%M%S)-${b_sha:0:8}"
b_run="$b_racine/$b_base"; b_k=1
until mkdir "$b_run" 2>/dev/null; do b_k=$((b_k + 1)); b_run="$b_racine/$b_base-$b_k"; [ "$b_k" -lt 50 ] || b_die "impossible de créer un dossier neuf"; done
mkdir "$b_run/journaux" "$b_run/recus" "$b_run/tmp"
b_delai="${F104_DELAI:-600}"
{
	echo "pid: $$"
	echo "winpid: $(cat /proc/$$/winpid 2>/dev/null)"
	echo "commit: $b_sha"
	echo "arbre_commit: $(git -C "$b_repo" rev-parse "$b_sha:src" 2>/dev/null || echo '?')"
	echo "arbre_src: $b_arbre0"
	[ "$b_sale" != 0 ] && echo "src_modifie: $b_sale fichier(s) de src modifié(s) ou non suivi(s)"
	echo "depot: $b_repo"
	echo "lanceur: $b_lanceur"
	echo "lanceur_sha256: $(sha256sum < "$b_lanceur" | cut -c1-64)"
	echo "debut: $(date '+%Y-%m-%d %H:%M:%S')"
	echo "selection: $b_sel"
	echo "delai_s: $b_delai"
	echo "utilisateur: $(git -C "$b_repo" config user.name 2>/dev/null)"
	[ -n "${BANCS_SUITE_ID:-}" ] && echo "suite_id: $BANCS_SUITE_ID" # lancé par suite.sh (PID-heure) : « suite.sh arreter » arrête aussi la suite
} > "$b_run/meta.txt"
if ! b_preparer "$b_run" "$b_repo" "$b_sel"; then
	echo "ERREUR_INFRA : préparation du plan impossible (voir preparation.out ou la sortie d'erreur)" > "$b_run/fin.txt"
	perl "$b_bt/resume.pl" "$b_run" 2>/dev/null; echo "dossier : $b_run"; exit 3
fi
b_jeton="$(dirname "$b_lanceur")/r1-outils/jeton.sh"
b_cales="$b_run/tmp/cales"
mkdir -p "$b_cales" "$b_run/tmp/r1"
# Cales de trace : bash note le script lancé ; perl et sed notent, pour un fichier .luau reçu, le correctif, le fichier,
# s'il a changé (fichier modifié ou sortie différente du fichier) et le code de sortie. Rien d'autre n'est changé.
cat > "$b_cales/bash" <<'EOF'
#!/usr/bin/bash
if [ -n "${BANCS_TRACE:-}" ]; then
	for a in "$@"; do
		case "$a" in
			-c) break ;;
			-*) ;;
			*) case "$a" in *.sh) [ "${a#/}" = "$a" ] && a="$PWD/$a"; printf 'script\t%(%s)T\t%s\n' -1 "$a" >> "$BANCS_TRACE" ;; esac; break ;;
		esac
	done
fi
exec /usr/bin/bash "$@"
EOF
for b_outil in perl sed; do
	sed "s#@REEL@#/usr/bin/$b_outil#" > "$b_cales/$b_outil" <<'EOF'
#!/usr/bin/bash
reel=@REEL@
[ -n "${BANCS_TRACE:-}" ] || exec "$reel" "$@"
corr=""; cible=""
for a in "$@"; do
	case "$a" in
		*.pl|*.sed) if [ -f "$a" ]; then [ "${a#/}" = "$a" ] && a="$PWD/$a"; corr="${corr:+$corr+}$a"; fi ;;
		*.luau) [ -f "$a" ] && cible="$a" ;;
	esac
done
[ -n "$cible" ] || exec "$reel" "$@"
[ -n "$corr" ] || corr="(${reel##*/} en ligne)"
o0="$(/usr/bin/mktemp)"; o="$(/usr/bin/mktemp)"
/usr/bin/cp "$cible" "$o0"
"$reel" "$@" > "$o"; rc=$?
# Résultat : la sortie si le correctif écrit sur la sortie, sinon le fichier (corrigé en place ou non).
if [ -s "$o" ]; then nv="$o"; else nv="$cible"; fi
# 0 = inchangé ; 1 = substitution ; 2 = seulement du texte ajouté en tête (le fichier d'avant se retrouve tel quel à la fin)
t0="$(/usr/bin/stat -c %s "$o0")"; t1="$(/usr/bin/stat -c %s "$nv")"
if /usr/bin/cmp -s "$o0" "$nv"; then ch=0
elif [ "$t1" -gt "$t0" ] && /usr/bin/tail -c "$t0" "$nv" | /usr/bin/cmp -s - "$o0"; then ch=2
else ch=1; fi
printf 'correctif\t%(%s)T\t%s\t%s\t%s\t%s\t%s\n' -1 "${reel##*/}" "$corr" "$cible" "$ch" "$rc" >> "$BANCS_TRACE"
/usr/bin/cat "$o"; /usr/bin/rm -f "$o" "$o0"
exit "$rc"
EOF
done
chmod +x "$b_cales/bash" "$b_cales/perl" "$b_cales/sed"
# SIMULATION (démo, jamais par défaut) : BANCS_SIMULER_DIRNAME_VIDE=<fin du chemin d'un script> fait rater « dirname » pour
# ce script (sortie vide, code 1), comme un fork raté sous charge (finale du 28/11 : « cd: null directory » dans
# a262-banc/corrige.sh, puis perl "/patch.pl"). Notée dans meta.txt.
if [ -n "${BANCS_SIMULER_DIRNAME_VIDE:-}" ]; then
	echo "simulation: dirname vide pour *${BANCS_SIMULER_DIRNAME_VIDE} (BANCS_SIMULER_DIRNAME_VIDE)" >> "$b_run/meta.txt"
	cat > "$b_cales/dirname" <<EOF
#!/usr/bin/bash
case "\${1:-}" in *"${BANCS_SIMULER_DIRNAME_VIDE}") exit 1 ;; esac
exec /usr/bin/dirname "\$@"
EOF
	chmod +x "$b_cales/dirname"
fi
b_signal() {
	trap '' INT TERM
	echo "interrompu par un signal le $(date '+%Y-%m-%d %H:%M:%S')" > "$b_run/fin.txt"
	b_arreter "$b_run" "$$" >> "$b_run/arret.txt" 2>&1
	b_note_fin_src
	perl "$b_bt/resume.pl" "$b_run" > "$b_run/resume.txt" 2>&1
	cat "$b_run/resume.txt"
	exit 130
}
trap b_signal INT TERM
trap '[ -n "$b_run" ] && rm -rf "$b_run/tmp"' EXIT
# Même environnement que le lanceur : sa préparation, lue en source (HOME des correctifs globaux, variables, BANCS filtré).
export TMPDIR="$b_run/tmp" R1_RUN="$b_run/tmp/r1"
ONLY="$b_sel"
source "$b_run/preparation.sh" "$b_repo" > /dev/null 2>&1
if ! printf '%s\n' "${BANCS[@]}" | cmp -s - "$b_run/entrees-retenues.txt"; then
	echo "ERREUR_INFRA : les entrées lues au lancement diffèrent du plan" > "$b_run/fin.txt"; perl "$b_bt/resume.pl" "$b_run"; exit 3
fi
[ -n "$b_jobs" ] || b_jobs="$(bash "$b_jeton" --n)"
b_un() { # clé id script argument
	local t0 t1 rc
	t0=$(date +%s)
	if [ -f "$3" ]; then
		BANCS_TRACE="$b_run/journaux/$1.trace" PATH="$b_cales:$PATH" bash "$b_jeton" timeout "$b_delai" bash "$3" "$4" > "$b_run/journaux/$1.log" 2>&1
		rc=$?
	else
		: > "$b_run/journaux/$1.log"; rc=127
	fi
	t1=$(date +%s)
	perl "$b_bt/recu.pl" "$b_run" "$1" "$2" "$3" "$4" "$rc" "$t0" "$t1" "$H" > "$b_run/recus/.$1.tmp" && mv "$b_run/recus/.$1.tmp" "$b_run/recus/$1.recu"
}
echo "lancement : $b_run ($(grep -vc '^#' "$b_run/plan.tsv") scénario(s), $b_jobs à la fois)"
while IFS=$'\t' read -r b_c b_i b_s b_a b_st _; do
	case "$b_c" in '#'*|'') continue ;; esac
	( b_un "$b_c" "$b_i" "$b_s" "$b_a" ) < /dev/null &
	echo "$!" >> "$b_run/pids"
	while [ "$(jobs -rp | wc -l)" -ge "$b_jobs" ]; do wait -n || true; done
done < "$b_run/plan.tsv"
wait
echo "terminé le $(date '+%Y-%m-%d %H:%M:%S')" > "$b_run/fin.txt"
b_note_fin_src
perl "$b_bt/resume.pl" "$b_run" > "$b_run/resume.txt" 2>&1; b_rc=$?
cat "$b_run/resume.txt"
# Code de sortie = celui de resume.pl (13/12) : 0 seulement si tout est SUCCES ou DESACTIVE, avec au moins un SUCCES, et
# si src n a pas changé pendant le lancement.
exit "$b_rc"

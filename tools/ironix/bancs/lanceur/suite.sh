#!/usr/bin/env bash
# Suite complète en deux phases (décision de Cantin du 05/12 soir) : a171 est lancé une seule fois par suite, par la vraie
# entrée du lanceur, dans une phase où les autres bancs sont finis et où aucun agent ne lance de banc ; ses 23
# scénarios restent en série. Ne modifie ni bancs.sh, ni jeton.sh, ni recu.pl, ni le lanceur.
#   bash suite.sh lancer [--repo D] [--jobs N] [--relancer-a171]
#        phase 1 : tous les bancs du lanceur sauf a171 (bancs.sh lancer <ids>) ;
#        phase 2 : a171 seul, délai SUITE_A171_DELAI (1500 s par défaut), lancé seulement quand aucun jeton de banc
#                  n'est pris (attente SUITE_ATTENTE_MIN minutes au plus, 30 par défaut, sinon refus) ;
#                  un reçu SUCCES d'a171 déjà obtenu sur le même arbre src et le même lanceur est réutilisé
#                  (--relancer-a171 pour le relancer quand même) ;
#        puis le verdict commun.
#   bash suite.sh a171 [--repo D]            phase 2 seule (après un délai dépassé, ou si la phase 1 vient d'une autre suite)
#   bash suite.sh verdict <suite> [<a171>]   verdict commun ; sans <a171> : le reçu a171 valide le plus récent
# Verdict commun (écrit aussi dans <suite>/suite-verdict.txt) :
#   VERT       tous les scénarios du plan complet ont un reçu SUCCES, sur le même arbre src et le même lanceur ;
#   ROUGE      au moins un ECHEC_JEU ou ERREUR_LANCEUR (hors délai dépassé d'a171) : liste donnée ;
#   INCOMPLET  sinon : reçu absent, a171 au délai (motif « délai dépassé » gardé), versions ou lanceurs différents,
#              src modifié hors commit. La suite reste INCOMPLET jusqu'à un verdict d'a171 sur la même version.
# « Même version » = même arbre git de src (git rev-parse <commit>:src), pas le même commit : un commit qui ne
# touche que docs/ garde les reçus.
set -u
s_bt="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
s_bancs="$s_bt/bancs.sh"
s_depot="$(cd "$s_bt" && s_g="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" && [ -n "$s_g" ] && cd "$s_g/.." && pwd)" || s_depot="$(cd "$s_bt/../../../.." && pwd)"
s_racine="${BANCS_LANCEMENTS:-$s_depot/.lancements-bancs}"
s_jetons="${R1_JETONS_DIR:-$s_depot/.jetons-bancs}"
s_die() { echo "suite.sh : $*" >&2; exit 2; }

s_meta() { sed -n "s/^$2: //p" "$1/meta.txt" 2>/dev/null | head -1; } # <dossier> <clé>
s_recu() { sed -n "s/^$2: //p" "$1" 2>/dev/null | head -1; }          # <reçu> <clé>
# Arbre git de src au commit testé ; dépôt du lancement, sinon le dépôt principal (worktree d'agent déjà supprimé).
s_arbre() {
	local c; c="$(s_meta "$1" commit)"
	git -C "$(s_meta "$1" depot)" rev-parse "$c:src" 2>/dev/null || git -C "$s_depot" rev-parse "$c:src" 2>/dev/null || echo "?"
}

# Jetons pris par un processus vivant (un jeton dont le porteur est mort ne compte pas).
s_jetons_pris() {
	local j p n=0
	for j in "$s_jetons"/*; do
		[ -d "$j" ] || continue
		p="$(cat "$j/pid" 2>/dev/null)"
		if [ -z "$p" ] || kill -0 "$p" 2>/dev/null; then n=$((n + 1)); fi
	done
	echo "$n"
}

# s_dernier <lancement> : dossier écrit par bancs.sh (ligne « lancement : <dossier> » de sa sortie)
s_dossier_de() { sed -n 's/^lancement : \(.*\) ([0-9]* scénario.*$/\1/p' "$1" | head -1; }

# Reçu a171 SUCCES le plus récent sur le même arbre src et le même lanceur que <suite> ; rien sinon.
s_a171_valide() {
	local suite="$1" arbre sha d r
	arbre="$(s_arbre "$suite")"; sha="$(s_meta "$suite" lanceur_sha256)"
	for d in $(ls -1d "$s_racine"/*/ 2>/dev/null | sort -r); do
		d="${d%/}"; r="$d/recus/a171.recu"
		[ -f "$r" ] && [ "$(s_recu "$r" fin_du_recu)" = oui ] && [ "$(s_recu "$r" verdict)" = SUCCES ] || continue
		[ -z "$(s_meta "$d" src_modifie)" ] && [ "$(s_meta "$d" lanceur_sha256)" = "$sha" ] && [ "$(s_arbre "$d")" = "$arbre" ] || continue
		echo "$d"; return 0
	done
	return 1
}

s_verdict() {
	local suite="${1%/}" a171="${2:-}" out cle r v fin motif src rouges="" incomplets="" notes="" n=0 ok=0
	[ -f "$suite/meta.txt" ] && [ -f "$suite/plan.tsv" ] || s_die "verdict : $suite n'est pas un dossier de lancement"
	[ -s "$suite/entrees-completes.txt" ] || s_die "verdict : $suite/entrees-completes.txt absent"
	if [ -z "$a171" ]; then a171="$(s_a171_valide "$suite")" || a171=""; fi
	a171="${a171%/}"
	out="$suite/suite-verdict.txt"
	{
		echo "VERDICT COMMUN DE LA SUITE (suite.sh, $(date '+%Y-%m-%d %H:%M:%S'))"
		echo "Phase 1 : $suite (commit $(s_meta "$suite" commit | cut -c1-8), arbre src $(s_arbre "$suite" | cut -c1-8))"
		if [ -n "$a171" ]; then
			echo "Phase a171 : $a171 (commit $(s_meta "$a171" commit | cut -c1-8), arbre src $(s_arbre "$a171" | cut -c1-8))"
		else
			echo "Phase a171 : aucun lancement d'a171 sur cette version"
		fi
	} > "$out"
	# Version : même arbre src, même lanceur, pas de src modifié hors commit.
	[ -n "$(s_meta "$suite" src_modifie)" ] && notes+="phase 1 lancée avec src modifié hors commit ($(s_meta "$suite" src_modifie)) ; "
	if [ -n "$a171" ]; then
		[ -n "$(s_meta "$a171" src_modifie)" ] && notes+="a171 lancé avec src modifié hors commit ; "
		[ "$(s_arbre "$a171")" = "$(s_arbre "$suite")" ] || notes+="a171 testé sur un autre arbre src que la phase 1 ; "
		[ "$(s_meta "$a171" lanceur_sha256)" = "$(s_meta "$suite" lanceur_sha256)" ] || notes+="a171 lancé avec un autre lanceur que la phase 1 ; "
	fi
	# Plan complet = tableau BANCS du lanceur lu par la phase 1 ; chaque clé prise dans la phase 1, a171 dans sa phase.
	while IFS=: read -r cle _; do
		[ -n "$cle" ] || continue
		n=$((n + 1))
		if [ "$cle" = a171 ] && [ -n "$a171" ]; then r="$a171/recus/a171.recu"; else r="$suite/recus/$cle.recu"; fi
		[ -f "$r" ] || { incomplets+="$cle (pas de reçu) ; "; continue; }
		# Une seule lecture du reçu : fin, verdict, motif.
		IFS=$'\t' read -r fin v motif < <(awk -F': ' '$1=="fin_du_recu"{f=$2} $1=="verdict"{v=$2} $1=="motif"{sub(/^motif: ?/,""); m=$0} END{printf "%s\t%s\t%s\n", f, v, m}' "$r")
		[ "$fin" = oui ] || { incomplets+="$cle (pas de reçu final) ; "; continue; }
		case "$v" in
			SUCCES) ok=$((ok + 1)) ;;
			ECHEC_JEU)
				if [ "$cle" = a171 ] && [ "${motif#délai dépassé}" != "$motif" ]; then incomplets+="a171 ($motif) ; "
				else rouges+="$cle ($motif) ; "; fi ;;
			*) rouges+="$cle ($v : $motif) ; " ;;
		esac
	done < "$suite/entrees-completes.txt"
	if [ -n "$rouges" ]; then v=ROUGE; elif [ -n "$incomplets$notes" ]; then v=INCOMPLET; else v=VERT; fi
	{
		echo "Scénarios du plan complet : $n ; SUCCES : $ok"
		[ -n "$rouges" ] && echo "En échec : ${rouges% ; }"
		[ -n "$incomplets" ] && echo "Incomplets : ${incomplets% ; }"
		[ -n "$notes" ] && echo "Version : ${notes% ; }"
		echo "VERDICT : $v"
	} >> "$out"
	# À l'écran, chaque ligne coupée à 600 caractères ; la liste complète reste dans le fichier.
	awk -v f="$out" '{ if (length($0) > 600) print substr($0, 1, 600) " … (suite dans " f ")"; else print }' "$out"
	[ "$v" = VERT ]
}

# Phase a171 : attend qu'aucun jeton ne soit pris, lance a171 seul, note tout jeton pris par un autre pendant la phase.
s_phase_a171() {
	local repo="$1" attente="${SUITE_ATTENTE_MIN:-30}" t=0 log d pid pris max=0
	while [ "$(s_jetons_pris)" != 0 ]; do
		[ "$t" -ge $((attente * 60)) ] && { echo "suite.sh : phase a171 refusée, des bancs tiennent encore un jeton après $attente min ($s_jetons)" >&2; return 3; }
		[ "$t" = 0 ] && echo "phase a171 : attente de la fin des autres bancs (jetons pris : $(s_jetons_pris))"
		sleep 5; t=$((t + 5))
	done
	log="$(mktemp)"
	F104_DELAI="${SUITE_A171_DELAI:-1500}" bash "$s_bancs" lancer --repo "$repo" a171 > "$log" 2>&1 &
	pid=$!
	# Le jeton d'a171 compte pour 1 ; au-delà, un autre banc a tourné pendant la phase.
	while kill -0 "$pid" 2>/dev/null; do pris="$(s_jetons_pris)"; [ "$pris" -gt "$max" ] && max="$pris"; sleep 5; done
	wait "$pid"
	cat "$log"
	d="$(s_dossier_de "$log")"; rm -f "$log"
	[ -n "$d" ] && [ -d "$d" ] || { echo "suite.sh : dossier du lancement d'a171 introuvable" >&2; return 3; }
	[ "$max" -gt 1 ] && echo "phase_non_reservee: jusqu'à $max jetons pris pendant a171 (un autre banc a tourné)" >> "$d/meta.txt"
	S_A171="$d"
}

s_cmd="${1:-}"; shift || true
s_repo="$s_depot"; s_jobs=(); s_relancer=0
case "$s_cmd" in
verdict)
	[ -n "${1:-}" ] || s_die "verdict <dossier de la suite> [<dossier d'a171>]"
	s_verdict "$1" "${2:-}"; exit $?
	;;
a171|lancer)
	while [ $# -gt 0 ]; do
		case "$1" in
			--repo) s_repo="$2"; shift 2 ;;
			--jobs) s_jobs=(--jobs "$2"); shift 2 ;;
			--relancer-a171) s_relancer=1; shift ;;
			*) s_die "option inconnue : $1" ;;
		esac
	done
	;;
*) sed -n '2,22p' "$0"; exit 2 ;;
esac

if [ "$s_cmd" = a171 ]; then
	s_phase_a171 "$s_repo" || exit $?
	echo "a171 : $S_A171 ; verdict commun : bash $0 verdict <dossier de la phase 1> $S_A171"
	exit 0
fi

# ---- lancer : phase 1 ----
s_ids="$(bash "$s_bancs" planifier --tsv 2>/dev/null | awk -F'\t' 'NR > 1 && $2 != "a171" { print $2 }' | sort -u | tr '\n' ' ')"
[ -n "${SUITE_IDS:-}" ] && s_ids="$SUITE_IDS" # essai du script sur une petite sélection (jamais pour une vraie suite)
[ -n "$s_ids" ] || s_die "plan vide (bancs.sh planifier --tsv)"
s_log="$(mktemp)"
echo "phase 1 : $(echo $s_ids | wc -w) scénario(s), a171 à part"
bash "$s_bancs" lancer --repo "$s_repo" "${s_jobs[@]}" $s_ids 2>&1 | tee "$s_log"
s_suite="$(s_dossier_de "$s_log")"; rm -f "$s_log"
[ -n "$s_suite" ] && [ -d "$s_suite" ] || s_die "dossier de la phase 1 introuvable"
# ---- phase 2 : a171, réutilisé s'il est déjà vert sur la même version ----
S_A171=""
if [ "$s_relancer" = 0 ] && S_A171="$(s_a171_valide "$s_suite")"; then
	echo "phase a171 : reçu SUCCES réutilisé ($S_A171, même arbre src et même lanceur)"
else
	s_phase_a171 "$s_repo" || { s_verdict "$s_suite" ""; exit 3; }
fi
s_verdict "$s_suite" "$S_A171"

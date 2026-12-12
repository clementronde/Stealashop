#!/usr/bin/env bash
# Suite complète en deux phases (décisions de Cantin du 05/12 soir et du 06/12) : a171 est lancé une seule fois par suite,
# par la vraie entrée du lanceur, dans une phase réservée où les autres bancs sont finis ; ses 23 scénarios restent en
# série. Ne modifie ni bancs.sh, ni recu.pl, ni le lanceur.
#   bash suite.sh lancer [--repo D] [--jobs N] [--relancer-a171] [--forcer]
#        refus de démarrer (13/12), sauf --forcer : src du dépôt (contenu réel, bancs.sh arbre) différent d origin/main
#                  (git fetch tenté), ou plus de luau.exe en cours que de jetons pris (bancs hors jetons : la suite aurait
#                  des délais) ;
#        phase 1 : tous les bancs du lanceur sauf a171 (bancs.sh lancer <ids>) ;
#        phase 2 : a171 seul, délai SUITE_A171_DELAI (1500 s par défaut) ; le créneau est réservé (fichier
#                  .jetons-bancs/reserve : jeton.sh fait attendre tout autre banc avant de lui donner un jeton), puis
#                  a171 part quand aucun jeton n'est plus pris (attente SUITE_ATTENTE_MIN minutes au plus, 30 par
#                  défaut, sinon refus) ; un jeton pris par un autre banc pendant a171 est noté (phase_non_reservee) ;
#                  un reçu SUCCES d'a171 déjà obtenu est réutilisé seulement si son empreinte est identique (voir plus
#                  bas ; --relancer-a171 pour le relancer quand même) ;
#        puis le verdict commun.
#   bash suite.sh a171 [--repo D]            phase 2 seule (après un délai dépassé, ou si la phase 1 vient d'une autre suite)
#   bash suite.sh verdict <suite> [<a171>]   verdict commun ; sans <a171> : celui de <suite>/a171.txt, sinon un reçu
#                                            a171 réutilisable (même empreinte)
#   bash suite.sh empreinte <a171> [<suite>] empreinte d'un lancement d'a171 et comparaison avec ce que lancerait <suite>
#   bash suite.sh arreter <dossier>          arrête la suite qui a lancé ce dossier (phase 1 ou a171) : suite.sh d abord (sinon
#                                            il enchaînerait), sa réservation, puis chacun de ses lancements pas finis
#                                            (bancs.sh arreter) ; un dossier lancé hors suite : bancs.sh arreter seul
# Verdict commun (écrit aussi dans <suite>/suite-verdict.txt) :
#   VERT       tous les scénarios du plan complet ont un reçu SUCCES (ou DESACTIVE, raison listée) sur le même arbre src,
#              a171 compris ;
#   ROUGE      au moins un ECHEC_JEU, ERREUR_BANC, ERREUR_INFRA (ou ERREUR_LANCEUR d avant le 13/12) : liste donnée ;
#   INCOMPLET  sinon : reçu absent, DELAI (délai dépassé, jamais un échec du jeu), INCOMPLET, versions différentes, a171 sans
#              empreinte prouvée identique, src modifié hors commit. La suite reste INCOMPLET jusqu'à un verdict d'a171.
# « Même version » = même arbre git de src (git rev-parse <commit>:src), pas le même commit : un commit de docs seules
# garde les reçus. Les bancs ne lisent du dépôt que src (vérifié le 06/12 : les couches copient src, tools, docs et
# *.md, mais aucun script de la chaîne d'a171 ne lit autre chose que src, et luau.exe n'a pas d'accès aux fichiers).
# Empreinte d'a171 (<dossier a171>/empreinte-a171.txt, écrite après le lancement) : arbre src ; ligne d'a171 du
# lanceur ; correctifs globaux (globaux.tsv) ; sha256 de chaque script et correctif notés dans journaux/a171.trace, de
# chaque fichier des dossiers où ils se trouvent (et de leur sous-dossier patches : bancs, faux Roblox, .pre.luau, et
# un fichier ajouté y change l'empreinte), des fichiers et dossiers de bancs que ces scripts nomment en dur, de l'outil
# du lanceur (bancs.sh, recu.pl, plan.pl, extrait.pl, resume.pl) et de luau.exe. Un fichier modifié pendant le
# lancement rend l'empreinte « non prouvable ». Réutilisation = même empreinte recalculée aujourd'hui avec la trace du
# reçu ; un reçu sans empreinte (ancien suite.sh, bancs.sh seul) n'est jamais réutilisé.
set -u
s_bt="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
s_bancs="$s_bt/bancs.sh"
s_depot="$(cd "$s_bt" && s_g="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" && [ -n "$s_g" ] && cd "$s_g/.." && pwd)" || s_depot="$(cd "$s_bt/../../../.." && pwd)"
s_racine="${BANCS_LANCEMENTS:-$s_depot/.lancements-bancs}"
s_jetons="${R1_JETONS_DIR:-$s_depot/.jetons-bancs}"
s_reserve="${R1_RESERVE:-$s_jetons/reserve}"
s_die() { echo "suite.sh : $*" >&2; exit 2; }

s_meta() { sed -n "s/^$2: //p" "$1/meta.txt" 2>/dev/null | head -1; } # <dossier> <clé>
s_recu() { sed -n "s/^$2: //p" "$1" 2>/dev/null | head -1; }          # <reçu> <clé>
# Arbre git de src réellement testé (meta arbre_src, bancs.sh depuis le 13/12) ; à défaut, celui du commit testé, lu dans le
# dépôt du lancement, sinon le dépôt principal (worktree d agent déjà supprimé).
s_arbre() {
	local c; c="$(s_meta "$1" arbre_src)"
	[ -n "$c" ] && [ "$c" != "?" ] && { echo "$c"; return; }
	c="$(s_meta "$1" commit)"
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

# s_dossier_de <sortie de bancs.sh> : dossier écrit par bancs.sh (ligne « lancement : <dossier> »)
s_dossier_de() { sed -n 's/^lancement : \(.*\) ([0-9]* scénario.*$/\1/p' "$1" | head -1; }
# src changé pendant une phase : noté par bancs.sh (src_change_pendant, arbre réel de src au début et à la fin ; verdict INCOMPLET).

# ---- empreinte d'a171 ----
# s_empreinte_calc <trace> <lanceur.sh> <arbre src> <globaux.tsv> : texte de l'empreinte, recalculé avec les fichiers
# d'aujourd'hui ; les chemins des notes sont écrits relatifs au dossier des bancs (notes/…).
s_empreinte_calc() {
	local trace="$1" lanceur="$2" arbre="$3" globaux="$4" notes f d t
	notes="$(dirname "$lanceur")"
	# Le lanceur copié dans un dossier de lancement : le dossier des bancs est celui de meta.txt (lanceur:).
	[ -f "$notes/meta.txt" ] && notes="$(dirname "$(s_meta "$notes" lanceur)")"
	echo "arbre_src: $arbre"
	echo "entree: $(grep -m1 '^[[:space:]]*"a171:' "$lanceur" | sed 's/^[[:space:]]*//')"
	sed 's/^/global: /' "$globaux" 2>/dev/null
	{
		# 1. scripts et correctifs notés par la trace (un correctif à plusieurs fichiers : « a+b »)
		awk -F'\t' '$1=="script"{print $3} $1=="correctif" && $4 !~ /^\(/{n=split($4,a,"+"); for(i=1;i<=n;i++) print a[i]}' "$trace"
	} | sort -u > "$s_tmp/notes1"
	{
		cat "$s_tmp/notes1"
		# 2. tous les fichiers de leurs dossiers et du sous-dossier patches (fichiers lus par cat, .pre.luau, tests…)
		sed 's#/[^/]*$##' "$s_tmp/notes1" | sort -u | awk '{print $0; print $0 "/patches"}' > "$s_tmp/dossiers"
		# 3. fichiers et dossiers de bancs nommés en dur dans les scripts de la chaîne (« a134-banc/autres-bancs/a101 »)
		grep -ohE '[A-Za-z0-9_.-]+-bancs?(/[A-Za-z0-9_.-]+)+' $(grep '\.sh$' "$s_tmp/notes1") 2>/dev/null | sort -u | sed "s#^#$notes/#" | while read -r t; do
			if [ -f "$t" ]; then echo "$t"; elif [ -d "$t" ]; then echo "$t" >> "$s_tmp/dossiers"; fi
		done
		# Un seul find pour tous les dossiers (fichiers du dossier lui-même, sans descendre).
		sort -u "$s_tmp/dossiers" | while read -r d; do [ -d "$d" ] && printf '%s\0' "$d"; done | xargs -0 -r sh -c 'find "$@" -maxdepth 1 -type f' _ 2>/dev/null
	} | grep -v '/\.lancements-bancs/' | sort -u > "$s_tmp/fichiers"
	{
		# Un seul sha256sum pour tous les fichiers (un appel par fichier coûtait plus d'une minute sous Windows).
		tr '\n' '\0' < "$s_tmp/fichiers" | xargs -0 -r sha256sum 2>/dev/null | sed "s#^\\\\##; s#^\([0-9a-f]\{64\}\) [ *]#fichier: \1 #; s# $notes/# notes/#"
		(cd "$s_bt" && sha256sum bancs.sh recu.pl plan.pl extrait.pl resume.pl) | sed 's#^\([0-9a-f]\{64\}\) [ *]#fichier: \1 outil/#'
		echo "fichier: $(sha256sum < "$HOME/.rokit/bin/luau.exe" | cut -c1-64) luau.exe"
	} | sort -k3
}

# s_empreinte_ecrire <dossier a171> : écrit <dossier>/empreinte-a171.txt juste après le lancement.
s_empreinte_ecrire() {
	local d="$1" e="$1/empreinte-a171.txt" chg
	s_empreinte_calc "$d/journaux/a171.trace" "$d/lanceur.sh" "$(s_arbre "$d")" "$d/globaux.tsv" > "$e"
	# Un fichier de la chaîne plus récent que le début du lancement : on ne sait pas quelle version a servi.
	chg="$(tr '\n' '\0' < "$s_tmp/fichiers" | xargs -0 -r sh -c 'find "$@" -maxdepth 0 -newer "$0"' "$d/plan.tsv" 2>/dev/null | head -3 | tr '\n' ' ')"
	[ -n "$chg" ] && echo "non_prouvable: fichier(s) modifié(s) pendant le lancement : $chg" >> "$e"
	echo "empreinte_a171: $(sha256sum < "$e" | cut -c1-64) ($(grep -c '^fichier: ' "$e") fichiers)" >> "$d/meta.txt"
}

# s_empreinte_ok <dossier a171> <suite> : 0 si a171 lancé pour <suite> le serait aujourd'hui à l'identique ; raison
# sur la sortie sinon.
s_empreinte_ok() {
	local a="${1%/}" suite="${2%/}" e="${1%/}/empreinte-a171.txt" diffl
	[ -z "$(s_meta "$a" src_modifie)" ] || { echo "a171 lancé avec src modifié hors commit"; return 1; }
	[ -z "$(s_meta "$a" src_change_pendant)" ] || { echo "src changé pendant le lancement d a171"; return 1; }
	[ -f "$e" ] || { echo "lancement sans empreinte (ancien suite.sh ou bancs.sh seul) : rien ne prouve que sa chaîne est la même"; return 1; }
	grep -q '^non_prouvable:' "$e" && { grep -m1 '^non_prouvable:' "$e"; return 1; }
	diffl="$(diff <(grep -v '^non_prouvable:' "$e") <(s_empreinte_calc "$a/journaux/a171.trace" "$suite/lanceur.sh" "$(s_arbre "$suite")" "$suite/globaux.tsv") | grep '^[<>]' | head -2 | tr '\n' ' ')"
	[ -z "$diffl" ] || { echo "empreinte différente : ${diffl:0:400}"; return 1; }
	return 0
}

# Reçu a171 SUCCES réutilisable pour <suite> (même empreinte), le plus récent ; rien sinon (raison sur l'erreur).
s_a171_valide() {
	local suite="${1%/}" arbre d r raison premier=""
	arbre="$(s_arbre "$suite")"
	for d in $(ls -1d "$s_racine"/*/ 2>/dev/null | sort -r); do
		d="${d%/}"; r="$d/recus/a171.recu"
		[ -f "$r" ] && [ "$(s_recu "$r" fin_du_recu)" = oui ] && [ "$(s_recu "$r" verdict)" = SUCCES ] || continue
		[ "$(s_arbre "$d")" = "$arbre" ] || continue
		if raison="$(s_empreinte_ok "$d" "$suite")"; then echo "$d"; return 0; fi
		[ -n "$premier" ] || premier="$d : $raison"
	done
	[ -n "$premier" ] && echo "suite.sh : aucun reçu a171 réutilisable (le plus récent sur le même arbre src, $premier)" >&2
	return 1
}

s_verdict() {
	local suite="${1%/}" a171="${2:-}" out cle r v fin motif verifs rouges="" incomplets="" notes="" desactives="" n=0 ok=0 raison
	[ -f "$suite/meta.txt" ] && [ -f "$suite/plan.tsv" ] || s_die "verdict : $suite n'est pas un dossier de lancement"
	[ -s "$suite/entrees-completes.txt" ] || s_die "verdict : $suite/entrees-completes.txt absent"
	[ -z "$a171" ] && [ -f "$suite/a171.txt" ] && a171="$(head -1 "$suite/a171.txt")"
	if [ -z "$a171" ]; then a171="$(s_a171_valide "$suite")" || a171=""; fi
	a171="${a171%/}"
	out="$suite/suite-verdict.txt"
	{
		echo "VERDICT COMMUN DE LA SUITE (suite.sh, $(date '+%Y-%m-%d %H:%M:%S'))"
		echo "Phase 1 : $suite (commit $(s_meta "$suite" commit | cut -c1-8), arbre src $(s_arbre "$suite" | cut -c1-8))"
		if [ -n "$a171" ]; then
			echo "Phase a171 : $a171 (commit $(s_meta "$a171" commit | cut -c1-8), arbre src $(s_arbre "$a171" | cut -c1-8))"
		else
			echo "Phase a171 : aucun lancement d'a171 retenu pour cette version"
		fi
	} > "$out"
	# Version : même arbre src, pas de src modifié hors commit ; a171 lancé par la phase 2 de cette suite, ou empreinte
	# prouvée identique.
	[ -n "$(s_meta "$suite" src_modifie)" ] && notes+="phase 1 lancée avec src modifié hors commit ($(s_meta "$suite" src_modifie)) ; "
	[ -n "$(s_meta "$suite" src_change_pendant)" ] && notes+="src changé pendant la phase 1 ($(s_meta "$suite" src_change_pendant)) ; "
	if [ -n "$a171" ]; then
		[ "$(s_arbre "$a171")" = "$(s_arbre "$suite")" ] || notes+="a171 testé sur un autre arbre src que la phase 1 ; "
		[ -n "$(s_meta "$a171" src_change_pendant)" ] && notes+="src changé pendant a171 ($(s_meta "$a171" src_change_pendant)) ; "
		if [ "$(s_meta "$a171" suite_phase1)" = "$suite" ]; then
			[ -n "$(s_meta "$a171" src_modifie)" ] && notes+="a171 lancé avec src modifié hors commit ; "
		elif ! raison="$(s_empreinte_ok "$a171" "$suite")"; then
			notes+="a171 : $raison ; "
		fi
		[ -n "$(s_meta "$a171" phase_non_reservee)" ] && echo "Trace : phase a171 non réservée ($(s_meta "$a171" phase_non_reservee))" >> "$out"
	fi
	# Plan complet = tableau BANCS du lanceur lu par la phase 1 ; chaque clé prise dans la phase 1, a171 dans sa phase.
	while IFS=: read -r cle _; do
		[ -n "$cle" ] || continue
		n=$((n + 1))
		if [ "$cle" = a171 ] && [ -n "$a171" ]; then r="$a171/recus/a171.recu"; else r="$suite/recus/$cle.recu"; fi
		[ -f "$r" ] || { incomplets+="$cle (pas de reçu) ; "; continue; }
		# Une seule lecture du reçu : fin, verdict, motif.
		IFS=$'\t' read -r fin v verifs motif < <(awk -F': ' 'BEGIN{n="?"} $1=="fin_du_recu"{f=$2} $1=="verdict"{v=$2} $1=="verifications"{n=$2} $1=="motif"{sub(/^motif: ?/,""); m=$0} END{printf "%s\t%s\t%s\t%s\n", f, v, n, m}' "$r")
		[ "$fin" = oui ] || { incomplets+="$cle (pas de reçu final) ; "; continue; }
		# Anciens reçus (avant le 13/12) : délai dépassé classé ECHEC_JEU = DELAI ; SUCCES à 0 vérification = DESACTIVE
		# (« SAUTÉ », « remplacé ») ou INCOMPLET (même règle que resume.pl).
		[ "$v" = ECHEC_JEU ] && [ "${motif#délai dépassé}" != "$motif" ] && v=DELAI
		if [ "$v" = SUCCES ] && [ "$verifs" = 0 ] && [ "${motif#*sans nombre}" = "$motif" ]; then
			case "$motif" in *SAUTÉ*|*remplacé*) v=DESACTIVE ;; *) v=INCOMPLET ;; esac
		fi
		case "$v" in
			SUCCES) ok=$((ok + 1)) ;;
			DESACTIVE) ok=$((ok + 1)); desactives+="$cle ; " ;;
			DELAI|INCOMPLET) incomplets+="$cle ($v : $motif) ; " ;;
			*) rouges+="$cle ($v : $motif) ; " ;;
		esac
	done < "$suite/entrees-completes.txt"
	if [ -n "$rouges" ]; then v=ROUGE; elif [ -n "$incomplets$notes" ]; then v=INCOMPLET; else v=VERT; fi
	{
		echo "Scénarios du plan complet : $n ; SUCCES ou DESACTIVE : $ok"
		[ -n "$desactives" ] && echo "DESACTIVE (raison dans chaque reçu) : ${desactives% ; }"
		[ -n "$rouges" ] && echo "En échec : ${rouges% ; }"
		[ -n "$incomplets" ] && echo "Incomplets : ${incomplets% ; }"
		[ -n "$notes" ] && echo "Version : ${notes% ; }"
		echo "VERDICT : $v"
	} >> "$out"
	# À l'écran, chaque ligne coupée à 600 caractères ; la liste complète reste dans le fichier.
	awk -v f="$out" '{ if (length($0) > 600) print substr($0, 1, 600) " … (suite dans " f ")"; else print }' "$out"
	[ "$v" = VERT ]
}

# Garde de départ d une suite complète (13/12, session a171 du 05/12 : 3 h 37 de suites sans verdict utile) : 0 si src
# du dépôt = origin/main et aucun luau.exe hors jetons ; raisons sur l erreur sinon.
s_garde() {
	local a m nl nj img="${SUITE_IMAGE_LUAU:-luau.exe}" raisons=""
	timeout 30 git -C "$1" fetch -q origin 2>/dev/null || echo "suite.sh : git fetch origin impossible, comparaison avec l origin/main local" >&2
	a="$(bash "$s_bancs" arbre "$1")"; m="$(git -C "$1" rev-parse origin/main:src 2>/dev/null || echo '?')"
	[ "$a" = "$m" ] || raisons+="src de $1 (arbre ${a:0:8}, modifications locales comprises) diffère d origin/main (arbre ${m:0:8}) : une suite ne vaut que pour un code poussé ; "
	nl="$(tasklist.exe //FI "IMAGENAME eq $img" //NH 2>/dev/null | grep -ci "^$img")"; nj="$(s_jetons_pris)"
	[ "${nl:-0}" -le "$nj" ] || raisons+="$nl $img en cours pour $nj jeton(s) pris : bancs hors jetons (orphelins d un arrêt ?) ; "
	[ -z "$raisons" ] && return 0
	echo "suite.sh : suite refusée : ${raisons% ; } (--forcer pour passer outre)" >&2; return 1
}

# Phase a171 : réserve le créneau, attend qu'aucun jeton ne soit pris, lance a171 seul, note tout jeton pris par un
# autre pendant la phase, écrit l'empreinte. <suite> (facultatif) : dossier de la phase 1, noté dans le meta d'a171.
s_phase_a171() {
	local repo="$1" suite="${2:-}" attente="${SUITE_ATTENTE_MIN:-30}" t=0 log d pid pris max=0 rp
	rp="$(cat "$s_reserve" 2>/dev/null)"
	if [ -n "$rp" ] && [ "$rp" != $$ ] && kill -0 "$rp" 2>/dev/null; then
		echo "suite.sh : une autre phase a171 tient déjà le créneau (PID $rp, $s_reserve)" >&2; return 3
	fi
	mkdir -p "$s_jetons"
	echo $$ > "$s_reserve.$$" && mv -f "$s_reserve.$$" "$s_reserve"
	echo "phase a171 : créneau réservé ($s_reserve) ; les autres bancs attendent leur jeton jusqu'à la fin d'a171"
	while [ "$(s_jetons_pris)" != 0 ]; do
		if [ "$t" -ge $((attente * 60)) ]; then
			rm -f "$s_reserve"
			echo "suite.sh : phase a171 refusée, des bancs tiennent encore un jeton après $attente min ($s_jetons)" >&2; return 3
		fi
		[ "$t" = 0 ] && echo "phase a171 : attente de la fin des bancs déjà partis (jetons pris : $(s_jetons_pris))"
		sleep 5; t=$((t + 5))
	done
	log="$(mktemp)"
	R1_RESERVE_OK=$$ F104_DELAI="${SUITE_A171_DELAI:-1500}" bash "$s_bancs" lancer --repo "$repo" a171 > "$log" 2>&1 &
	pid=$!
	# Le jeton d'a171 compte pour 1 ; au-delà, un autre banc a tourné pendant la phase (lancé sans jeton.sh, ou
	# avant la réservation).
	while kill -0 "$pid" 2>/dev/null; do pris="$(s_jetons_pris)"; [ "$pris" -gt "$max" ] && max="$pris"; sleep 5; done
	wait "$pid"
	rm -f "$s_reserve"
	cat "$log"
	d="$(s_dossier_de "$log")"; rm -f "$log"
	[ -n "$d" ] && [ -d "$d" ] || { echo "suite.sh : dossier du lancement d'a171 introuvable" >&2; return 3; }
	[ "$max" -gt 1 ] && echo "phase_non_reservee: jusqu'à $max jetons pris pendant a171 (un autre banc a tourné)" >> "$d/meta.txt"
	[ -n "$suite" ] && echo "suite_phase1: ${suite%/}" >> "$d/meta.txt"
	s_empreinte_ecrire "$d"
	echo "phase a171 : $(s_meta "$d" empreinte_a171 | sed 's/^/empreinte /')$(grep -m1 '^non_prouvable:' "$d/empreinte-a171.txt" | sed 's/^/ ; /')"
	S_A171="$d"
}

s_tmp="$(mktemp -d)"
trap 'rm -rf "$s_tmp"' EXIT
s_cmd="${1:-}"; shift || true
s_repo="$s_depot"; s_jobs=(); s_relancer=0; s_forcer=0
case "$s_cmd" in
verdict)
	[ -n "${1:-}" ] || s_die "verdict <dossier de la suite> [<dossier d'a171>]"
	s_verdict "$1" "${2:-}"; r=$?; rm -rf "$s_tmp"; exit $r
	;;
arreter)
	[ -f "${1:-}/meta.txt" ] || s_die "arreter <dossier d un lancement (phase 1 ou a171)>"
	si="$(s_meta "${1%/}" suite_id)"; sp="${si%%-*}"
	if [ -z "$si" ]; then bash "$s_bancs" arreter "${1%/}"; rm -rf "$s_tmp"; exit 0; fi
	# suite.sh d abord (PID vérifié : toujours un suite.sh), sinon il enchaînerait sur la phase suivante.
	if grep -q "suite\.sh" "/proc/$sp/cmdline" 2>/dev/null; then kill -9 "$sp" && echo "suite.sh (PID $sp) arrêté"; else echo "suite.sh (PID $sp) déjà fini"; fi
	[ "$(cat "$s_reserve" 2>/dev/null)" = "$sp" ] && rm -f "$s_reserve" && echo "réservation d a171 levée"
	for d in $(grep -lx "suite_id: $si" "$s_racine"/*/meta.txt 2>/dev/null); do
		d="${d%/meta.txt}"; [ -f "$d/fin.txt" ] || bash "$s_bancs" arreter "$d"
	done
	rm -rf "$s_tmp"; exit 0
	;;
empreinte)
	[ -d "${1:-}" ] || s_die "empreinte <dossier d'a171> [<dossier de la suite>]"
	if [ -f "${1%/}/empreinte-a171.txt" ]; then grep -v '^fichier: ' "${1%/}/empreinte-a171.txt"; grep -c '^fichier: ' "${1%/}/empreinte-a171.txt" | sed 's/$/ fichiers/'; else echo "pas d'empreinte dans ${1%/}"; fi
	if [ -n "${2:-}" ]; then
		if raison="$(s_empreinte_ok "$1" "$2")"; then echo "réutilisable pour ${2%/} : empreinte identique"; else echo "pas réutilisable pour ${2%/} : $raison"; fi
	fi
	rm -rf "$s_tmp"; exit 0
	;;
a171|lancer)
	while [ $# -gt 0 ]; do
		case "$1" in
			--repo) s_repo="$2"; shift 2 ;;
			--jobs) s_jobs=(--jobs "$2"); shift 2 ;;
			--relancer-a171) s_relancer=1; shift ;;
			--forcer) s_forcer=1; shift ;;
			*) s_die "option inconnue : $1" ;;
		esac
	done
	;;
*) sed -n '2,/^set -u$/{/^set -u$/!p}' "$0"; exit 2 ;;
esac
# Chaque lancement de cette suite note suite_id (bancs.sh), lu par « arreter ».
export BANCS_SUITE_ID="$$-$(date +%s)"
# Fin : dossier temporaire et réservation (si la phase a171 est coupée).
trap 'rm -rf "$s_tmp"; [ "$(cat "$s_reserve" 2>/dev/null)" = $$ ] && rm -f "$s_reserve"' EXIT

if [ "$s_cmd" = a171 ]; then
	s_phase_a171 "$s_repo" || exit $?
	echo "a171 : $S_A171 ; verdict commun : bash $0 verdict <dossier de la phase 1> $S_A171"
	exit 0
fi

# ---- lancer : phase 1 ----
if [ "$s_forcer" = 0 ]; then s_garde "$s_repo" || { rm -rf "$s_tmp"; exit 2; }; fi
s_ids="$(bash "$s_bancs" planifier --tsv 2>/dev/null | awk -F'\t' 'NR > 1 && $2 != "a171" { print $2 }' | sort -u | tr '\n' ' ')"
[ -n "${SUITE_IDS:-}" ] && s_ids="$SUITE_IDS" # essai du script sur une petite sélection (jamais pour une vraie suite)
[ -n "$s_ids" ] || s_die "plan vide (bancs.sh planifier --tsv)"
s_log="$(mktemp)"
echo "phase 1 : $(echo $s_ids | wc -w) scénario(s), a171 à part"
bash "$s_bancs" lancer --repo "$s_repo" "${s_jobs[@]}" $s_ids 2>&1 | tee "$s_log"
s_suite="$(s_dossier_de "$s_log")"; rm -f "$s_log"
[ -n "$s_suite" ] && [ -d "$s_suite" ] || s_die "dossier de la phase 1 introuvable"
# ---- phase 2 : a171, réutilisé seulement si son empreinte est identique ----
S_A171=""
if [ "$s_relancer" = 0 ] && S_A171="$(s_a171_valide "$s_suite")"; then
	echo "phase a171 : reçu SUCCES réutilisé ($S_A171, empreinte identique)"
	echo "$S_A171" > "$s_suite/a171.txt"; echo "réutilisé, empreinte identique vérifiée le $(date '+%Y-%m-%d %H:%M:%S')" >> "$s_suite/a171.txt"
else
	s_phase_a171 "$s_repo" "$s_suite" || { s_verdict "$s_suite" ""; exit 3; }
	echo "$S_A171" > "$s_suite/a171.txt"; echo "lancé en phase 2 de cette suite" >> "$s_suite/a171.txt"
fi
s_verdict "$s_suite" "$S_A171"

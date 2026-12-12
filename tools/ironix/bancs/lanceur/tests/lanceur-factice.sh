#!/usr/bin/env bash
# Lanceur factice (13/12) pour rejouer.sh : même forme que run-all-bancs.finale.sh (extrait.pl en lit les mêmes repères),
# mais ses entrées sont les bancs factices de bancs/, chacun reproduisant un défaut des outils.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"
BANCS=(
	"ok:$H/bancs/ok.sh:$REPO"
	"echec:$H/bancs/echec.sh:$REPO"
	"vide:$H/bancs/vide.sh:$REPO"
	"saute:$H/bancs/saute.sh:$REPO"
	"dort:$H/bancs/dort.sh:$REPO"
	"require:$H/bancs/require.sh:$REPO"
	"crashsaute:$H/bancs/crash-saute.sh:$REPO"
	"jeucrash:$H/bancs/jeu-crash.sh:$REPO"
	"infra:$H/bancs/infra.sh:$REPO"
	"arret:$H/bancs/arret.sh:$REPO"
	"oksansnombre:$H/bancs/ok-sans-nombre.sh:$REPO"
	"changesrc:$H/bancs/change-src.sh:$REPO"
	"long:$H/bancs/long.sh:$REPO"
)
if [ -n "${ONLY:-}" ]; then
	kept=()
	for entry in "${BANCS[@]}"; do
		case " $ONLY " in *" ${entry%%:*} "*) kept+=("$entry") ;; esac
	done
	BANCS=("${kept[@]}")
fi
JOBS="${JOBS:-$(bash "$H/r1-outils/jeton.sh" --n)}"
OUTDIR="$(mktemp -d)"; export R1_RUN="$OUTDIR"
trap 'rm -rf "$OUTDIR"' EXIT
i=0
for entry in "${BANCS[@]}"; do
	i=$((i + 1))
	rest="${entry#*:}"; script="${rest%%:*}"; arg="${rest#*:}"
	( bash "$H/r1-outils/jeton.sh" timeout "${F104_DELAI:-600}" bash "$script" "$arg" > "$OUTDIR/$i.out" 2>&1 ) &
	while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do wait -n || true; done
done
wait

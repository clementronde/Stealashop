#!/usr/bin/env bash
# Banc pc1712-donnees-profilstore (T-636, Cantin 17/12 tard : « tu peux le faire toi-même » ; partie données).
# Ce que les bancs d'avant ne montraient pas : argent253 (partie K) rejoue l'arrêt du serveur sur un FAUX ProfileStore
# (ordre recopié). Ici, le VRAI src/server/Packages/ProfileStore.luau tourne en mode Access sur un faux Roblox minimal
# (ordonnanceur de task, Heartbeat, DataStore en mémoire, BindToClose lancé comme à l'arrêt) avec le câblage du départ de
# DataService (contrôlé dans ses sources) :
#   S1 arrêt du serveur avec deux joueurs : plaques encaissées avant l'écriture finale, vente au receleur, objet rangé,
#      objet de 3 000 000 kg, session libérée, fini en moins de 30 s ;
#   S2 relance sur un nouveau serveur : tout est là au même poids, l'objet vendu absent ;
#   S3 départ normal : écritures du départ une seule fois, puis arrêt : rien d'encaissé deux fois ;
#   S4 sources : DataService branche ses écritures sur OnLastSave (gardé), OnSessionEnd, ordre de releaseProfile,
#      Features.ShutdownCashSafe / ShutdownCashSafeDev.
# Preuve du rouge (toujours jouée, sur des copies temporaires de ProfileStore.luau ; chaque mutant DOIT échouer) :
#   sans-lastsave   la ligne « profile.OnLastSave:Fire(...) » retirée : plaques perdues à l'arrêt ;
#   sans-attente    BindToClose n'attend plus la fin des écritures : serveur coupé avant la sauvegarde.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc pc1712-donnees-profilstore"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
emit() { # $1 = clé, $2 = fichier
	printf 'SOURCES["%s"] = [==========[\n' "$1"
	tr -d '\r' < "$2"
	printf '\n]==========]\n'
}
build() { # $1 = sortie, $2 = ProfileStore.luau à utiliser
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		emit "server/Packages/ProfileStore.luau" "$2"
		emit "server/Services/DataService.luau" "$SRC/server/Services/DataService.luau"
		emit "shared/Config/Features.luau" "$SRC/shared/Config/Features.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$1"
}
result() { # $1 = sortie du luau -> « c f » ou vide
	printf '%s\n' "$1" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1 | sed -E 's/^([0-9]+) vérification.*, ([0-9]+) échec.*/\1 \2/'
}
PS="$SRC/server/Packages/ProfileStore.luau"
[ -f "$PS" ] || { echo "$NAME : $PS absent : 0 vérification(s), 1 échec(s)"; exit 1; }

# 1. Vrai code
build "$T/run.luau" "$PS"
out=$("$LUAU" "$(w "$T/run.luau")" 2>&1)
cf=$(result "$out")
if [ -z "$cf" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
c=${cf% *}; f=${cf#* }
echo "  vrai code : $c vérification(s), $f échec(s)"

# 2. Mutants (preuve du rouge) : chacun doit échouer
mut_ok=0; mut_bad=0
mutant() { # $1 = nom, $2 = programme perl appliqué à ProfileStore.luau
	local m="$T/ps-$1.luau" mo mcf
	tr -d '\r' < "$PS" | perl -0pe "$2" > "$m"
	if cmp -s <(tr -d '\r' < "$PS") "$m"; then
		echo "  mutant $1 : NON APPLIQUÉ (ProfileStore a changé)"; mut_bad=$((mut_bad + 1)); return
	fi
	build "$T/mut-$1.luau" "$m"
	mo=$("$LUAU" "$(w "$T/mut-$1.luau")" 2>&1)
	mcf=$(result "$mo")
	if [ -n "$mcf" ] && [ "${mcf#* }" -gt 0 ]; then
		echo "  mutant $1 : rouge comme attendu (${mcf#* } échec(s)) :"
		printf '%s\n' "$mo" | grep -E "^ÉCHEC" | head -4 | sed -E 's/^ÉCHEC /      rouge attendu : /'
		mut_ok=$((mut_ok + 1))
	else
		echo "  mutant $1 : PAS ROUGE ($mcf) : le banc ne voit pas ce défaut"
		mut_bad=$((mut_bad + 1))
	fi
}
mutant sans-lastsave 's/\n\t\tprofile\.OnLastSave:Fire\(last_save_reason or "Manual"\)\n/\n/'
mutant sans-attente 's/while on_close_save_job_count > 0 or ActiveProfileLoadJobs > 0 or ActiveProfileSaveJobs > 0 do\n\t\t\ttask\.wait\(\)\n\t\tend/-- attente retirée (mutant)/'

total=$((c + 2))
fails=$((f + mut_bad))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$c" -gt 0 ] || exit 1
exit $((fails > 0))

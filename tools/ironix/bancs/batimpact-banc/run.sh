#!/usr/bin/env bash
# Banc batimpact (26/12 ; L-580, Features.BatImpactFeel ; docs/claude/notes/2026-12-26_coup_de_batte.md) : un coup de batte qui touche
# dans la rue plie la cible sur la batte, puis l'envoie. Trois faux Roblox déjà en service, vrai code du jeu :
#   serveur-on, serveur-off    BatService (faux d'a32, comme batte2512) : heure du contact, pli, envol, fin, objet lâché, interruptions,
#                              second coup, home run, zone safe ; off : le ragdoll d'avant
#   client-on, client-off, client-absente   BatController, BatImpact, AnimationController, StrikeFeel (faux et pistes de battecorps) :
#                              vitesses, arrêt, secousse, traînée, pose d'avance chez le frappeur, chute de la cible
#   triche-on, triche-off      AntiCheatService (faux d'antitriche2212), Features.AntiCheat2212 allumée et coupée : l'envol retardé est couvert
#   <scénario>:<mutant>        une ligne du vrai code cassée : au moins un échec attendu
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
#   ANCIEN=1, avec serveur-off : dépôt d'avant ce changement ; le ragdoll d'un coup dans la rue, jugé par les mêmes attentes.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"; shift || true
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$(cd "$ROOT" && pwd)/src" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"; LABEL="banc batimpact"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
A32="$NOTES/a37-banc/autres-bancs/a32-banc"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
AT="$H/../antitriche2212-banc"
SCENARIOS="${*:-serveur-on serveur-off client-on client-off client-absente triche-on triche-off \
serveur-on:attente serveur-on:ping serveur-on:pret serveur-on:homerun serveur-on:scene serveur-on:mort serveur-on:autre serveur-on:saut serveur-on:regard serveur-on:poussee serveur-on:ordre serveur-on:zone serveur-off:interrupteur \
client-on:depart client-on:relais client-on:arret client-on:trainee client-on:refus client-on:double client-on:sol client-on:chezmoi client-on:porteur client-on:clic client-off:interrupteur triche-on:sansavis}"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
sources() { # fichiers de src → SOURCES[…]
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
corps() { # assemble une fois chaque faux Roblox
	[ -f "$T/$1.luau" ] && return
	case "$1" in
	serveur) {
		cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau"
		sources shared server/Services/BatService.luau server/Services/PvP/BatRewind.luau client/Controllers/BatController.luau
		cat "$A32/setup.luau"
	} ;;
	client) {
		cat "$A16/stubs.luau" "$A16/../../ext-carve.luau"
		sources shared client/Controllers/BatController.luau client/Controllers/UI/CameraShake.luau
		printf 'REAL_ANIMATION_CONTROLLER = [==========[\n'; cat "$SRC/client/Controllers/AnimationController.luau"; printf '\n]==========]\n'
		cat "$H/client-pre.luau"
		echo 'EVENTS.Running = true'
		tr -d '\r' < "$H/../coups2212-banc/pre.luau" | awk '/^-- Pistes simulées/ { on = 1 } on { print }'
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
	} ;;
	triche) {
		echo 'SOURCES = {}'
		sources shared/Config server/Services/AntiCheatService.luau server/Services/UnboxService.luau
		cat "$AT/faux.luau"
	} ;;
	esac | tr -d '\r' > "$T/$1.luau"
}
total=0; fails=0
for name in $SCENARIOS; do
	part=${name%%-*}
	corps "$part"
	{ echo "SCENARIO = \"$name\" ANCIEN = $([ -n "${ANCIEN:-}" ] && echo true || echo false) VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"; cat "$T/$part.luau"; tr -d '\r' < "$H/$part.luau"; } > "$T/run.luau"
	f="$T/$(printf '%s' "$name" | tr ':' '-').txt"
	timeout 300 "$LUAU" "$(cygpath -w "$T/run.luau")" 2>&1 | tr -d '\r' > "$f"
	if [ "${VERBOSE:-}" = 1 ]; then cat "$f"; fi
	line=$(grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$f" | tail -1)
	if [ -z "$line" ]; then tail -15 "$f" | cut -c1-300; echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"; total=$((total + 1)); fails=$((fails + 1)); continue; fi
	c=$(printf '%s' "$line" | sed -E 's/.*[^0-9]([0-9]+) vérification.*/\1/; s/^([0-9]+) vérification.*/\1/'); r=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) .*/\1/')
	if [ "$name" != "${name#*:}" ]; then
		total=$((total + 1))
		if [ "$r" = 0 ] || grep -qE "ÉCHEC erreur|ERREUR dans" "$f"; then echo "  ÉCHEC mutant $name : resté vert ou en erreur"; fails=$((fails + 1))
		else echo "  mutant $name : rouge comme attendu ($r) : $(grep -m1 ÉCHEC "$f" | sed 's/.*ÉCHEC //' | cut -c1-170)"; fi
		continue
	fi
	grep -E "ÉCHEC|ERREUR" "$f" | cut -c1-300
	if grep -q "ERREUR dans" "$f"; then r=$((r + 1)); fi
	echo "  $name : $c contrôles, $r raté(s)"; total=$((total + c)); fails=$((fails + r))
done
echo "$LABEL : $total vérification(s), $fails échec(s)"
exit $((fails > 0))

#!/usr/bin/env bash
# Banc fidelitechase (audit copie conforme du 15/12, décision de Cantin ; docs/claude/notes/2026-12-15_audit-copie-conforme.md,
# partie A1 § 2) : ressenti de la poursuite repris de tools/clement/feel2_proto.luau, derrière Features.ProtoFidelityChase /
# ProtoFidelityChaseDev. Les attentes sont les valeurs du prototype, écrites en littéraux (jamais lues dans Config).
#   musique-on   allumé : MUS_Heist monte en 0,6 s (proto:149) et descend en 0,5 s (proto:122)
#   musique-off  coupé : MUS_Heist monte et descend en 2 s (Music.FadeTime d'avant), comme avant
#   phrases-on   allumé : phrases du vigile = liste du proto (proto:47) avec « COME HERE! », répétitions possibles (proto:843)
#   phrases-off  coupé : « COME BACK HERE! », jamais deux fois la même d'affilée, comme avant
#   wiring       interrupteurs : ProtoFidelityChase = true (PROD = DEV, Cantin 17/12), ProtoFidelityChaseDev = true
# Faux Roblox : celui d'a42 (musique, comme le banc a477) et celui d'a68 (bulle, comme le banc a71), dans les notes de bancs.
#   bash run.sh [racine du dépôt] [scénarios…]     VERBOSE=1 : lignes ok ; KEEP=<dossier> : garde les fichiers assemblés
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
NAME="banc fidelitechase (poursuite fidèle à feel2_proto : MUS_Heist 0,6 / 0,5 s, « COME HERE! »)"
N="${NOTES_BANCS:-}"
if [ -z "$N" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && N="$d"; done
fi
A="$N/a71-banc/autres-bancs/a42-banc"
F="$N/a71-banc/autres-bancs/a68-banc"
for need in "$A/stubs.luau" "$A/setup.luau" "$F/stubs.luau" "$F/common.luau" "$F/pre.feel.luau"; do
	[ -f "$need" ] || { echo "$NAME : faux Roblox introuvable ($need) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
LUAU="$HOME/.rokit/bin/luau.exe"
SCENARIOS="${*:-musique-on musique-off phrases-on phrases-off wiring}"
FILES_MUSIC="shared client/Controllers/UI client/Controllers/ChaseController.luau client/Controllers/MusicController.luau client/Controllers/HeistController.luau client/Controllers/TheftAlertController.luau client/Controllers/NotifyController.luau client/Controllers/ZoneGateController.luau client/Controllers/StoreInfoController.luau client/Controllers/TruckController.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/TruckEventService.luau server/Services/PvPService.luau server/Services/ContractChecker.luau"
FILES_LINES="shared client/Controllers/UI client/Controllers/ChaseFeelController.luau client/Controllers/ChaseController.luau client/Controllers/MusicController.luau client/Controllers/NotifyController.luau client/Controllers/ZoneGateController.luau client/Controllers/StoreInfoController.luau client/Controllers/TruckController.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/TruckEventService.luau server/Services/ContractChecker.luau"
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
count() { tr -d '\r' < "$2" | grep -cE "$1"; }
TMP="$(mktemp -d)"
trap '[ -n "${KEEP:-}" ] && cp "$TMP"/*.luau "$KEEP"/ ; rm -rf "${TMP:?}"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	mode="${name##*-}" # on / off
	case "$name" in
	musique-*)
		{
			cat "$A/stubs.luau"
			sources "$FILES_MUSIC"
			echo "PROTO_ON = $([ "$mode" = on ] && echo true || echo false)"
			cat "$H/pre.musique.luau" "$A/setup.luau" "$H/tests.musique.luau"
		} > "$OUT" ;;
	phrases-*)
		{
			cat "$F/stubs.luau"
			sources "$FILES_LINES"
			echo "PROTO_ON = $([ "$mode" = on ] && echo true || echo false)"
			cat "$F/pre.feel.luau" "$H/pre.phrases.luau" "$A/setup.luau" "$F/common.luau" "$H/tests.phrases.luau"
		} > "$OUT" ;;
	wiring)
		FEA="$SRC/shared/Config/Features.luau"
		{
			echo "local FILES = {"
			echo "	Prod = $(count '^\sProtoFidelityChase = true,' "$FEA"),"
			echo "	Dev = $(count '^\sProtoFidelityChaseDev = true,' "$FEA"),"
			echo "}"
			cat "$H/tests.wiring.luau"
		} > "$OUT" ;;
	*) echo "scénario inconnu : $name"; total_fails=$((total_fails + 1)); continue ;;
	esac
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "([0-9]+) vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$NAME : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

#!/usr/bin/env bash
# Banc perf2 (18/12, perf phase 2 de Cantin) : Shared/Anim/TrackCache (une piste par Animator et par animation, libérée
# quand l'Animator quitte le jeu ; coupé = un LoadAnimation à chaque appel) exécuté sur de faux Animator, et
# ItemLoopController exécuté (vrai code) sur de faux objets : N retours près de la caméra = 1 seule piste chargée allumé,
# N pistes coupé ; nettoyage à la destruction ; mutant du cache détecté. Interrupteurs AnimTrackCache et PerfDiag lus dans
# le vrai Config/Features ; remote PerfDiagReport borné. Échoue avant le correctif (TrackCache absent).
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/perf2.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/Features.luau shared/Net/Definitions.luau shared/Anim/TrackCache.luau client/Controllers/ItemLoopController.luau client/Controllers/Reveal/Chest.luau client/Controllers/RewardsController.luau client/Controllers/PerfDiagController.luau server/Services/PerfDiagService.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		if [ -f "$ROOT/src/$f" ]; then tr -d '\r' < "$ROOT/src/$f"; fi
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc perf2 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc perf2 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

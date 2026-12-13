#!/usr/bin/env bash
# Banc l858 (13/12, catégorie bug ou idée de la boîte aux lettres, Features.FeedbackKind) : vrais Config/Feedback, Net/Definitions, Net/Validate et FeedbackService sur le faux Roblox du banc l858.
# FeedbackService (via loadstring) sur un faux Roblox (TextService, DataStoreService, DataService, Net) ; filtre appelé,
# bornes de longueur, limite par jour, délai, texte vide refusé, écriture groupée par jour, file bornée, Studio sans écriture.
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/l858.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/Feedback.luau shared/Config/DeepFreeze.luau shared/Net/Definitions.luau shared/Net/Validate.luau server/Services/FeedbackService.luau shared/Config/Features.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l858 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l858 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

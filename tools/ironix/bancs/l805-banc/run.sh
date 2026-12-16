#!/usr/bin/env bash
# Banc l805 (13/12, Clément : « l'écran de feedback ne fonctionne pas » à la boîte aux lettres ; Features.FeedbackPromptStreaming) :
# vrai FeedbackController (client) et vrai Config/Feedback sur un faux Roblox avec StreamingEnabled (Model taggé FeedbackBox
# arrivé avant ses pièces, PromptAnchor sortie puis rentrée du streaming). Invite « Send feedback » posée sur PromptAnchor,
# une seule par boîte, aucune sur le modèle rangé de ReplicatedStorage ; invite déclenchée = UI_Feedback ouvert ; choix BUG,
# texte, envoi (SendFeedback « [BUG] … ») et confirmation (FeedbackResult). Passe coupée (interrupteur à false) : comme avant
# (aucune invite si les pièces arrivent après le tag). Interrupteur lu dans Features : X = false, XDev = true.
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/l805.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/Feedback.luau shared/Config/DeepFreeze.luau client/Controllers/FeedbackController.luau shared/Config/Features.luau shared/FallbackSignal.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l805 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l805 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

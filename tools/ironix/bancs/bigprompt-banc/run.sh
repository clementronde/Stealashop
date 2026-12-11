#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc bigprompt (11/12, Cantin, PROD publique : « quand les objets sont énormes, on ne peut pas appuyer sur E ») :
# Shared/BigItemPrompt et HugeItems.GrabOn (Features.BigItemPrompt / BigItemPromptDev). Pour un objet Huge et Colossal
# (tailles de la vraie courbe Config/Weight) à chaque endroit de prise (objet sorti d'un rayon de magasin PNJ ou
# d'événement : camion, fourgon, Fortune Tower ; objet tombé au sol ; objet posé au sol de la boutique), l'invite est à
# hauteur atteignable, la portée du client et celle du serveur couvrent la taille ; objet normal inchangé ; interrupteur
# coupé = comme avant ; suivi chez le client (faux Heartbeat) ; branchements dans les contrôleurs et services.
# Vrais modules de src/shared dans un faux arbre script/require ; sources client et serveur lues pour les branchements.
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/bigprompt.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && find shared -name '*.luau' | sort; printf '%s\n' client/Controllers/HeistController.luau client/Controllers/BatController.luau \
		client/Controllers/UnboxController.luau server/Services/StoreHeistService.luau server/Services/UnboxService.luau \
		server/Services/BatService.luau server/Services/PvPService.luau) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc bigprompt : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc bigprompt : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

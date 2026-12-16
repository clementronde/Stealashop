#!/usr/bin/env bash
# Banc lotl1612 (chantier de fidélité du 16/12, lot L, F-048 et F-047 : replis signalés en DEV, Shared/FallbackSignal).
# Passes :
#   couverture   Luau seul, sources du dépôt en texte : la liste FallbackSignal.Known (nombres en littéraux), chaque repli
#                branché appelle Report avec son Id dans son fichier, chaque Report du code a son Id dans la liste, chaque
#                fichier client qui construit un ScreenGui / BillboardGui / SurfaceGui est un repli de la liste ou une
#                création du code déclarée ici (aucun repli connu n'échappe au signal), interrupteurs FallbackSignal (false)
#                et FallbackSignalDev (true) en fin de Features, ligne du ContractChecker branchée.
#   on / off     Faux Roblox d'a39 (stubs d'a164, ext29, ext38), Net remplacé par un faux qui note les envois et garde les
#                écouteurs. Vrais modules : Shared, Controllers/UI/Motion, HudController, FeedbackController,
#                LockpickController, ContractChecker. « on » : FallbackSignal allumé ; « off » : coupé (attentes = avant).
#                  - module seul : un repli signalé une seule fois (cause et chemin), retrait dit une fois ;
#                  - Feedback (F-047) : écran absent au Start = un signal ; écran de Clément arrivé ensuite = repli détruit,
#                    retrait dit, un seul envoi par appui ; coupé : rien dans la sortie, comme avant ;
#                  - Lockpick : écran absent = un signal pour deux tests ; écran de Clément arrivé après le repli (même nom) =
#                    repli détruit, retrait dit, un seul envoi par appui sur SON bouton, aucun nouveau signal ; coupé : le
#                    repli reste branché (défaut d'avant, constaté) ;
#                  - ContractChecker : écran incomplet = problème, autre classe = problème, billboard absent =
#                    avertissement, billboard présent = rien ; coupé : aucune ligne « Replis ».
#   bash run.sh [racine du dépôt]      PASSES="couverture on off" ; VERBOSE=1 : sortie complète
#   Base (rouge attendu) : bash run.sh <copie de la base, avec src/>
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc lotl1612 (replis signalés en DEV, F-048)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
[ -f "$A39/setup.luau" ] || { echo "$LABEL : faux Roblox d'a39 introuvable ($A39) : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

CFILES="shared server/Services/ContractChecker.luau client/Controllers/UI client/Controllers/HudController.luau client/Controllers/FeedbackController.luau client/Controllers/LockpickController.luau"
for PASS in ${PASSES:-couverture on off}; do
	OUT="$TMP/lotl.$PASS.luau"
	if [ "$PASS" = "couverture" ]; then
		{
			printf -- '--!nocheck\nSOURCES = {}\n'
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			sources "$SRC" "client shared server/Services/ContractChecker.luau"
			tr -d '\r' < "$ME/cover.luau"
		} > "$OUT"
		run "$PASS" "$OUT"
		continue
	fi
	{
		printf -- '--!nocheck\nLOTL_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
		sources "$SRC" "$CFILES"
		cat "$NOTES/a208-banc/common.luau"
		tr -d '\r' < "$ME/pre.luau"
		cat "$A39/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

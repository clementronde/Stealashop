#!/usr/bin/env bash
# Banc crochetsnap (Cantin 21/12 : « on appuie sur E et l'aiguille continue de partir » ; Features.LockpickSnap). Vrais
# LockpickController, Reveal/OpenPick, Shared/Lockpick, Config/Lockpick, Config/Features ; réseau simulé (aller 0, 50, 100,
# 250 ms et gigue), 60, 30 et 20 images/s, E, X manette, doigt, souris, appui perdu, client menteur. Passes :
#   on       aiguille figée à l'appui, verdict = ce que le joueur voyait, test suivant sans saut, bornes du serveur ;
#   off      copie de src, LockpickSnap et …Dev coupés : le défaut signalé est là (cause), réglages d'avant ;
#   mutants  sept copies de src où un morceau du correctif est retiré : la passe on doit rougir sur chacune.
#   trace    (à la main) relevé coupé, à comparer à celui d'un autre arbre : bash run.sh <racine> trace
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off mutants}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc crochetsnap (crochetage : aiguille figée à l'appui, LockpickSnap)"
FILES="shared/Config/DeepFreeze.luau shared/Config/Lockpick.luau shared/Config/Features.luau shared/Lockpick.luau client/Controllers/LockpickController.luau server/Services/Reveal/OpenPick.luau"
total=0; failed=0
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
copy() { rm -rf "$1"; for f in $FILES; do mkdir -p "$1/$(dirname "$f")"; tr -d '\r' < "$SRC/$f" > "$1/$f"; done; }
play() { # $1 copie, $2 passe → sortie
	{
		printf -- '--!nocheck\nPASS = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "$2" "$([ "${VERBOSE:-}" = "1" ] && echo true || echo false)"
		for f in $FILES; do printf 'SOURCES["%s"] = [==========[\n' "$f"; cat "$1/$f"; printf '\n]==========]\n'; done
		tr -d '\r' < "$H/tests.luau"
	} > "$1.luau"
	w="$1.luau"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$w")"
	"$LUAU" "$w" 2>&1
}
cut() { perl -pi -e 's/^(\t)LockpickSnap(Dev)? = true,/${1}LockpickSnap${2} = false,/' "$1/shared/Config/Features.luau"; }
for PASS in $PASSES; do
	if [ "$PASS" = "mutants" ]; then
		n=0
		while IFS='|' read -r file from to why; do
			[ -n "$file" ] || continue
			n=$((n + 1)); total=$((total + 1)); C="$TMP/m$n"; copy "$C"
			FROM="$from" TO="$to" perl -0pi -e '$n = s/\Q$ENV{FROM}\E/$ENV{TO}/; END { exit($n ? 0 : 3) }' "$C/$file" || { echo "  ÉCHEC mutant $n ($why) : texte introuvable"; failed=$((failed + 1)); continue; }
			out=$(play "$C" on)
			if printf '%s\n' "$out" | grep -qE "^banc crochetsnap on : [0-9]+ vérification\(s\), [1-9][0-9]* échec"; then
				echo "  mutant $n ($why) : rouge ($(printf '%s\n' "$out" | grep -c '^ÉCHEC') lignes)"
			else
				echo "  ÉCHEC mutant $n ($why) : pas rouge"; printf '%s\n' "$out" | tail -3; failed=$((failed + 1))
			fi
		done <<'M'
client/Controllers/LockpickController.luau|if not test.pressed then|if true then|l'aiguille continue après l'appui
client/Controllers/LockpickController.luau|pressedAt = shown|pressedAt = pressedAt|heure de l'appui au lieu de l'image vue
client/Controllers/LockpickController.luau|if round and round.seen and input ~= nil and isPointer(input) then|if false then|le relâché du doigt compte
shared/Lockpick.luau|if settings.Snap == true then math.min(seen, session.Deadline) else received|received|test suivant posé à la réception
shared/Lockpick.luau|settings.MaxLag = seen.MaxLag|settings.MaxLag = 0.3|borne d'avant (0,3 s)
shared/Lockpick.luau|return math.clamp(now - startAt, 0, math.max(settings.MaxShift or 0, 0))|return 0|aucun décalage d'affichage
shared/Lockpick.luau|t = math.clamp(t, received - maxLag, received)|t = math.max(t, received - maxLag)|heure future crue
M
		continue
	fi
	C="$TMP/$PASS"; copy "$C"
	if [ "$PASS" != "on" ]; then cut "$C"; fi
	if [ "$PASS" = "off" ] && ! grep -qE "^	LockpickSnapDev = false," "$C/shared/Config/Features.luau"; then echo "  off : LockpickSnapDev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	out=$(play "$C" "$PASS")
	if [ "${VERBOSE:-}" = "1" ] || [ "$PASS" = "trace" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|rror" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc crochetsnap $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -10; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

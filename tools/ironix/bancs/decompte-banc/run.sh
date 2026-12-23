#!/usr/bin/env bash
# Banc decompte (idée 8 du 22/12) : Features.CelebrationCountdown. Vrais CountdownService, EventService, ItemRainService,
# PlayerTitleService, Config/Countdown, LiveEvents, Titles, ItemRain et Features ; faux Roblox minimal et bouchons dans tests.luau.
#   on           interrupteur allumé ;
#   off          Features du fichier, comme en PROD (éteint ; allumé au DEV depuis le 23/12) : ni format, ni titre, ni service ;
#   mut-<nom>    une règle du vrai code cassée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
SCENARIOS="${*:-on off mut-encours mut-ecart mut-presents mut-parti mut-tard mut-unefois mut-choix mut-garde mut-don mut-arret mut-repart mut-heure mut-cle mut-pluie mut-nuit mut-autre mut-coupe}"
LABEL="banc decompte (compte à rebours de fête)"
if ! grep -q "CelebrationCountdown = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.CelebrationCountdown : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared/Config/Countdown shared/Config/DeepFreeze shared/Config/Features shared/Config/ItemRain shared/Config/LiveEvents shared/Config/Titles server/Services/CountdownService server/Services/EventService server/Services/ItemRainService server/Services/PlayerTitleService"
OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.$name.luau"
	{
		echo "SCENARIO = \"$name\""
		echo "SOURCES = {}"
		for f in $FILES; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$SRC/$f.luau"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; fi
	if [ "${name#mut-}" != "$name" ]; then
		total_checks=$((total_checks + 1))
		if printf '%s' "$line" | grep -q ", 0 échec(s)$"; then
			echo "  ÉCHEC mutant $name : resté vert"
			total_fails=$((total_fails + 1))
		else
			echo "  mutant $name : rouge comme attendu ($(printf '%s\n' "$out" | grep "ÉCHEC" | head -1 | sed -E 's/^ÉCHEC : /casse vue : /'))"
		fi
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

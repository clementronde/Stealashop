#!/usr/bin/env bash
# Banc nomjoueur (Cantin, 26/12, essai à deux : « parfois, c'est la fonte de base de Roblox qui revient » au-dessus des joueurs).
# Vrais PlayerTitleController, Config/Titles, Config/Disguise, Contract/Find, Cutscene/Hide, UI/LocalHide, HideOthersController et
# InvisibleController sur un faux Roblox minimal (faux.luau : instances, signaux immédiats, horloge à la main).
#   on          le nom du studio partout, une seule étiquette par tête, le nom de Roblox caché ; joueur caché : rien ne se voit
#   off         interrupteur PlayerTitles coupé : rien n'est posé ni branché
#   avant       le contrôleur d'avant (avant.luau, commit ed98927c8) : le bug doit se voir dans chaque cas nommé par tests.luau
#   mut-<nom>   « on » avec une ligne du vrai code cassée : au moins un échec attendu
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"
ROOT="${ROOT%/src}"
shift || true
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc nomjoueur"
SCENARIOS="${*:-on off avant mut-ajout mut-retrait mut-retour mut-garde mut-deguise mut-fin mut-differe mut-liens}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
checks=0
fails=0
for name in $SCENARIOS; do
	OUT="$TMP/$name.luau"
	{
		printf 'SCENARIO = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "$name" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		for f in shared/Config/DeepFreeze shared/Config/Titles shared/Config/Disguise shared/Contract/Find client/Controllers/PlayerTitleController client/Controllers/HideOthersController client/Controllers/InvisibleController client/Controllers/Cutscene/Hide client/Controllers/UI/LocalHide; do
			src="$ROOT/src/$f.luau"
			if [ "$name" = avant ] && [ "$f" = client/Controllers/PlayerTitleController ]; then src="$H/avant.luau"; fi
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$src"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/faux.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		continue
	fi
	[ "${VERBOSE:-}" = 1 ] && printf '%s\n' "$out"
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	case "$name" in
	mut-*)
		checks=$((checks + 1))
		if [ "$f" = 0 ]; then
			echo "  ÉCHEC mutant $name : resté vert"
			fails=$((fails + 1))
		else
			echo "  mutant $name : rouge comme attendu, $f raté(s), dont : $(printf '%s\n' "$out" | grep -m1 'ÉCHEC' | sed -E 's/^ *ÉCHEC //')"
		fi ;;
	*)
		[ "${VERBOSE:-}" = 1 ] || printf '%s\n' "$out" | grep -E "ÉCHEC|BUG VU" || true
		echo "  $name : $c contrôles, $f raté(s)"
		checks=$((checks + c))
		fails=$((fails + f)) ;;
	esac
done
echo "$LABEL : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))

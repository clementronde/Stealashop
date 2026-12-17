#!/usr/bin/env bash
# Banc crochetfilm (Cantin 17/12 tard : « le crochetage du colis empiète sur l'animation […] les deux se lancent en même
# temps » ; L-953 suite QTE, Clément 17/12 : « le film commence à la sortie du crochetage » ; Features.UnboxV29Qte /
# UnboxV29QteDev ; StoreHeistService.Pick.FilmHold ; repris de la branche de cb46dfe0, non fusionnée). Vrais StoreHeistService et
# Reveal/OpenPick sur le harnais gelé du banc a453 (comme crochetarbre-banc, partie « rayon »). Passes (tests.luau) :
#   reussi   jeu DEV, 4 tests réussis : « Picked » envoyé, AUCUN RevealStarted dans le même instant ni avant la fin du
#            résultat de la roue (ResultHold + FadeTime = 1,4 s), puis un seul RevealStarted, tirage à base + 6
#   rate     jeu DEV, 1er test raté : « Fail », même attente, tirage à la chance de base
#   parti    jeu DEV, ouvreur parti pendant l'attente : rien de figé, l'ouverture finit tout de suite
#   coupe    copie de src où UnboxV29QteDev = false : RevealStarted dans le même instant que « Picked » (comme avant)
# Rouge sur la base ed8a9aea (pas d'interrupteur ; sans lui, « reussi » voit RevealStarted dans l'instant du Picked).
# Une seule série par ouverture : un seul RevealStarted, aucune roue après le tirage, un seul départ de série.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
PASSES="${*:-reussi rate parti coupe}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
A453="$NOTES/a453-banc"
LABEL="banc crochetfilm (le film attend la fin du crochetage, UnboxV29Qte)"
total=0
failed=0
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT
F="$ROOT/src/shared/Config/Features.luau"
if ! tr -d '\r' < "$F" | grep -qE "^	UnboxV29Qte = true," || ! tr -d '\r' < "$F" | grep -qE "^	UnboxV29QteDev = true,"; then
	echo "ÉCHEC : interrupteurs UnboxV29Qte = true / UnboxV29QteDev = true absents (allumé aussi en PROD le 18/12) de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
COUPE="$TMP/src-off"
cp -r "$ROOT/src" "$COUPE"
perl -pi -e 's/^(\t)UnboxV29Qte(Dev)? = true,/${1}UnboxV29Qte${2} = false,/' "$COUPE/shared/Config/Features.luau"
tr -d '\r' < "$COUPE/shared/Config/Features.luau" | grep -qE "^	UnboxV29Qte(Dev)? = true," && { echo "ÉCHEC : copie coupée, UnboxV29Qte encore allumé"; failed=$((failed + 1)); }

sources() { # $1 racine src, $2 liste de fichiers et de dossiers
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
run() { # $1 nom de la passe, $2 fichier assemblé
	local out line c f w
	w="$2"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$2")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -12
		echo "  $1 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $1 : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}

SERVER_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/Reveal/OpenPick.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
for pass in $PASSES; do
	OUT="$TMP/$pass.luau"
	SRC="$ROOT/src"
	[ "$pass" = coupe ] && SRC="$COUPE"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A453/harnais/avant.luau"
		sources "$SRC" "$SERVER_FILES"
		cat "$A453/harnais/apres.luau"
		cat "$A453/harnais/head453.luau"
		echo "FILM_SCENARIO = \"$pass\""
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	run "$pass" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

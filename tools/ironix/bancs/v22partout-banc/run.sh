#!/usr/bin/env bash
# Banc v22partout (Cantin 16/12 : le film v22b de Clément dans toutes les ouvertures, sauf camions, fourgon blindé, Fortune
# Vault et tuto ; Features.UnboxCinemaEverywhere / UnboxCinemaEverywhereDev ; Reveal/Everywhere, RevealController.beginV22).
# Vrai Reveal/Everywhere et vrai Shared/UnboxPlan sur le faux Roblox d'a53 ; beginV22 d'aujourd'hui et celle de la base
# b16a0dc1 (beginv22-avant.txt) extraites et jouées sur les ouvertures recensées ; services du serveur lus comme du texte.
# Passes :
#   on    jeu DEV, fichier tel quel : caisse et colis offerts (récompenses, roue) prennent le film, posé du côté dégagé ;
#         objet exclusif de la caisse : le film refuse, l'ouverture d'aujourd'hui ; colis de rayon, tuto, crochetage,
#         spectateur, camions, fourgon, Fortune Vault : comme la base ; plafond du serveur ≥ 38,7 s ;
#   off   UnboxCinemaEverywhereDev coupé : chaque ouverture exactement comme la base ;
#   prod  jeu non DEV, fichier tel quel : film éteint, jamais consulté, comme la base.
# Rouge sur la base b16a0dc1 (ni Reveal/Everywhere, ni interrupteur).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off prod prodon}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc v22partout (film v22b partout, UnboxCinemaEverywhere)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
STUBS="$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
if [ ! -f "$STUBS" ] || [ ! -f "$SRC/client/Controllers/Reveal/Everywhere.luau" ]; then
	echo "ÉCHEC : faux Roblox d'a53 ou Reveal/Everywhere absent"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
F="$SRC/shared/Config/Features.luau"
if ! grep -qE "^	UnboxCinemaEverywhere = true," "$F" || ! grep -qE "^	UnboxCinemaEverywhereDev = true," "$F"; then
	echo "ÉCHEC : interrupteurs UnboxCinemaEverywhere = true (alignement du 17/12 tard ; avant : false) / UnboxCinemaEverywhereDev = true absents de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
for PASS in $PASSES; do
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY"
	cp -r "$SRC/shared" "$COPY/shared"
	mkdir -p "$COPY/client/Controllers/Reveal" "$COPY/client/Controllers/ShelfOpen" "$COPY/server/Services"
	cp "$SRC/client/Controllers/RevealController.luau" "$COPY/client/Controllers/"
	cp "$SRC/client/Controllers/Reveal/Everywhere.luau" "$COPY/client/Controllers/Reveal/"
	cp "$SRC/client/Controllers/ShelfOpen/CinemaV22.luau" "$SRC/client/Controllers/ShelfOpen/CinemaV22Scene.luau" "$COPY/client/Controllers/ShelfOpen/"
	for s in StoreHeistService MonetizationService TruckEventService ArmoredVanService FortuneTowerService; do
		cp "$SRC/server/Services/$s.luau" "$COPY/server/Services/"
	done
	CF="$COPY/shared/Config/Features.luau"
	# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : UnboxCinemaEverywhere = true dans le dépôt. off coupe UnboxCinemaEverywhere ET
	# UnboxCinemaEverywhereDev ; prod (jeu non DEV) coupe UnboxCinemaEverywhere seul : …Dev n'allume pas la PROD ; prodon : jeu non DEV, fichier tel quel, allumé.
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)UnboxCinemaEverywhere(Dev)? = true,/${1}UnboxCinemaEverywhere${2} = false,/' "$CF"
		if [ "$(grep -cE "^	UnboxCinemaEverywhere(Dev)? = false," "$CF")" != "2" ]; then echo "  off : UnboxCinemaEverywhere et UnboxCinemaEverywhereDev pas coupés"; failed=$((failed + 1)); continue; fi
	fi
	if [ "$PASS" = "prod" ]; then
		perl -pi -e 's/^(\t)UnboxCinemaEverywhere = true,/${1}UnboxCinemaEverywhere = false,/' "$CF"
		if ! grep -qE "^	UnboxCinemaEverywhere = false," "$CF" || ! grep -qE "^	UnboxCinemaEverywhereDev = true," "$CF"; then echo "  prod : UnboxCinemaEverywhere pas coupé seul"; failed=$((failed + 1)); continue; fi
	fi
	IS_DEV=true; { [ "$PASS" = "prod" ] || [ "$PASS" = "prodon" ]; } && IS_DEV=false
	OUT="$TMP/v22partout.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$STUBS"
		(cd "$COPY" && find shared client server -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		echo "SOURCES[\"shared/Config/ProductIds.luau\"] = \"return { IsDev = $IS_DEV, IsTest = false, PurchasesDisabled = true }\""
		printf 'BEGINV22_AVANT = [==========[\n'; tr -d '\r' < "$H/beginv22-avant.txt"; printf '\n]==========]\n'
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc v22partout $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

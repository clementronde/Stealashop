#!/usr/bin/env bash
# Banc t2tuto (L-941, lot T2 du 16/12, décision de Cantin ; Features.TutorialDirectRoll / TutorialDirectRollDev) : pendant
# le tuto de son ouvreur (attribut TutorialStep > 0), une ouverture de colis passe tout de suite au défilement des objets :
# ni film v22b, ni ouverture v5, ni colis montré, ni coups, ni croissance, ni éclatement.
# Les vraies fonctions directOn, beginChest et beginV22 de RevealController sont extraites et jouées avec des faux qui
# notent si le film v22b (CinemaV22Scene.Enabled) ou la v5 (Chest.Enabled) sont consultés ; de Reveal/Unbox, la vraie
# burstBoard et le vrai bloc ctx.Direct de Unbox.Begin sont joués sur un faux état ; Config/Features est lu dans la copie
# de la passe. burst-avant-l941.txt : le bloc de burst() de la base f40d9b7e (hors tuto, l'éclatement doit rester le même).
# Passes :
#   on    jeu DEV, fichier tel quel : tuto (TutorialStep 3) → ni v22b ni v5 consultés, Unbox.Begin avec Direct part de la
#         fin de l'éclatement (phase Burst, colis retiré) ; hors tuto (0, absent), scène de crochetage ou cinématique qui la
#         suit → consultés comme avant, Direct faux, Begin inchangé ;
#   off   TutorialDirectRollDev coupé : tuto compris, comme avant ;
#   prod  jeu non DEV, fichier tel quel (TutorialDirectRoll = false) : comme avant.
# Rouge sur la base f40d9b7e (ni interrupteur, ni directOn).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off prod prodon}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc t2tuto (ouverture du tuto sans film v22b ni v5, TutorialDirectRoll)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
F="$SRC/shared/Config/Features.luau"
if ! grep -qE "^	TutorialDirectRoll = true," "$F" || ! grep -qE "^	TutorialDirectRollDev = true," "$F"; then
	echo "ÉCHEC : interrupteurs TutorialDirectRoll = true (alignement du 17/12 tard ; avant : false) / TutorialDirectRollDev = true absents de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
total=0; failed=0
for PASS in $PASSES; do
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY"
	cp -r "$SRC/shared" "$COPY/shared"; mkdir -p "$COPY/client/Controllers"
	cp "$SRC/client/Controllers/RevealController.luau" "$COPY/client/Controllers/"
	mkdir -p "$COPY/client/Controllers/Reveal"; cp "$SRC/client/Controllers/Reveal/Unbox.luau" "$COPY/client/Controllers/Reveal/"
	CF="$COPY/shared/Config/Features.luau"
	# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : TutorialDirectRoll = true dans le dépôt. off coupe TutorialDirectRoll ET
	# TutorialDirectRollDev ; prod (jeu non DEV) coupe TutorialDirectRoll seul : …Dev n'allume pas la PROD ; prodon : jeu non DEV, fichier tel quel, allumé.
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)TutorialDirectRoll(Dev)? = true,/${1}TutorialDirectRoll${2} = false,/' "$CF"
		if [ "$(grep -cE "^	TutorialDirectRoll(Dev)? = false," "$CF")" != "2" ]; then echo "  off : TutorialDirectRoll et TutorialDirectRollDev pas coupés"; failed=$((failed + 1)); continue; fi
	fi
	if [ "$PASS" = "prod" ]; then
		perl -pi -e 's/^(\t)TutorialDirectRoll = true,/${1}TutorialDirectRoll = false,/' "$CF"
		if ! grep -qE "^	TutorialDirectRoll = false," "$CF" || ! grep -qE "^	TutorialDirectRollDev = true," "$CF"; then echo "  prod : TutorialDirectRoll pas coupé seul"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/t2tuto.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		for f in shared/Config/Features.luau client/Controllers/RevealController.luau client/Controllers/Reveal/Unbox.luau; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		printf 'BURST_AVANT = [==========[\n'; tr -d '\r' < "$H/burst-avant-l941.txt"; printf ']==========]\n'
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

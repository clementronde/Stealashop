#!/usr/bin/env bash
# Banc v29qte (L-953 suite QTE, Clément 17/12 : candidat V29-QTE raccordé ; Features.UnboxV29Qte / UnboxV29QteDev, lus avec
# UnboxV29 ; tools/clement/ouverture-v29-f27/V29-QTE/Raccord.md). Vrais ShelfOpen/V29Qte (Rendu, PartitionArcade, CadranPC
# de Clément), ShelfOpen/V29 (le film d'avant), ShelfOpen/CinemaV29Scene, Config et Shared sur le faux Roblox d'a53 ; vraies
# takeCamera, giveCamera, releaseOpener, stopV29, finish, beginV22, beginV29Pick et handOverPick de RevealController, et
# qteOn, close et openView de LockpickController, extraites et jouées avec des faux autour. Passes :
#   identique  V29Qte/Rendu, PartitionArcade et CadranPC = ceux de V29-QTE (fins de ligne LF), ni Demo, ni Donnees, ni
#              Tests, ni Sons ; V29/ inchangé (le film d'avant) et son Sons = celui de V29-QTE ; interrupteurs du fichier ;
#   on         src tel quel, jeu DEV : crochetage V29 de l'ouvreur (cumul, colis +8 % par réussite confirmée jusqu'à +32 %,
#              paires anciennes ignorées), passage au film dans la même image (crochetage fermé, film à sa taille, au même
#              pied, avec le même colis, jamais rejoué), durées du film (4,00 / 4,75 / 6,05 / 8,60 / 14,40 s), PickScale = 1
#              sans crochetage (tuto), annulation (mort, nouvelle ouverture, caméra changée) qui ferme chaque session,
#              CadranPC : roue plus petite et à droite au clavier, rendue au tactile et à la fermeture ;
#   off        copie de src, UnboxV29QteDev = false (modèle coupe.sh) : le crochetage de Reveal/Unbox, le film V29 d'avant
#              (Kraken 1,6 kg : 2,85 s), roue inchangée.
# Attentes en littéraux (Raccord.md : tableau des durées, +8 % par réussite jusqu'à +32 %, chute à 0,32 s, révélation à
# 2,64 s ; CadranPC : tailles calculées à la main pour un écran 1280 × 720).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-identique on off}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc v29qte (candidat V29-QTE raccordé, UnboxV29Qte)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
STUBS="$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
QTE="$ROOT/tools/clement/ouverture-v29-f27/V29-QTE"
OLD="$ROOT/tools/clement/ouverture-v29-f27/V29"
GAME="$SRC/client/Controllers/ShelfOpen"
total=0; failed=0
ok() { total=$((total + 1)); [ "${VERBOSE:-}" = "1" ] && echo "  ok   $1"; return 0; }
ko() { total=$((total + 1)); failed=$((failed + 1)); echo "  ÉCHEC $1"; }
if [ ! -f "$STUBS" ]; then
	echo "ÉCHEC : faux Roblox d'a53 absent ($STUBS)"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
sha() { tr -d '\r' < "$1" | sha256sum | cut -d' ' -f1; }
same() { [ -f "$1" ] && [ -f "$2" ] && [ "$(sha "$1")" = "$(sha "$2")" ]; }
for PASS in $PASSES; do
	if [ "$PASS" = "identique" ]; then
		before=$failed
		for f in Rendu PartitionArcade CadranPC; do
			if same "$GAME/V29Qte/$f.luau" "$QTE/$f.luau"; then ok "V29Qte/$f.luau du jeu identique à celui de V29-QTE"; else ko "V29Qte/$f.luau du jeu identique à celui de V29-QTE"; fi
		done
		n=$(find "$GAME/V29Qte" -type f | wc -l)
		if [ "$n" = "4" ] && [ -f "$GAME/V29Qte/.luaurc" ]; then ok "dossier V29Qte : Rendu, PartitionArcade, CadranPC et .luaurc seulement (ni Demo, ni Donnees, ni Tests)"; else ko "dossier V29Qte : quatre fichiers attendus ($n)"; fi
		# Coupé = le V29 d'avant : ses trois fichiers restent ceux du lot D ; Sons (gardé, 25 URI) = celui de V29-QTE.
		for f in Rendu PartitionArcade Sons; do
			if same "$GAME/V29/$f.luau" "$OLD/$f.luau"; then ok "V29/$f.luau (film d'avant) inchangé"; else ko "V29/$f.luau (film d'avant) inchangé"; fi
		done
		if same "$GAME/V29/Sons.luau" "$QTE/Sons.luau"; then ok "V29/Sons.luau = Sons.luau de V29-QTE (25 URI gardées)"; else ko "V29/Sons.luau = Sons.luau de V29-QTE"; fi
		if [ "$(sha "$GAME/V29Qte/Rendu.luau")" != "$(sha "$OLD/Rendu.luau")" ]; then ok "V29Qte/Rendu.luau n'est pas l'ancien Rendu"; else ko "V29Qte/Rendu.luau n'est pas l'ancien Rendu"; fi
		F="$SRC/shared/Config/Features.luau"
		if tr -d '\r' < "$F" | grep -qE "^	UnboxV29Qte = false," && tr -d '\r' < "$F" | grep -qE "^	UnboxV29QteDev = true,"; then ok "Config/Features : UnboxV29Qte = false et UnboxV29QteDev = true"; else ko "Config/Features : UnboxV29Qte = false et UnboxV29QteDev = true"; fi
		echo "  identique : $total vérification(s), $((failed - before)) échec(s)"
		continue
	fi
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY/client/Controllers"
	cp -r "$SRC/shared" "$COPY/shared"
	cp -r "$SRC/client/Controllers/ShelfOpen" "$COPY/client/Controllers/ShelfOpen"
	cp "$SRC/client/Controllers/RevealController.luau" "$SRC/client/Controllers/LockpickController.luau" "$COPY/client/Controllers/"
	CF="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)UnboxV29QteDev = true,/${1}UnboxV29QteDev = false,/' "$CF"
		if ! tr -d '\r' < "$CF" | grep -qE "^	UnboxV29QteDev = false,"; then echo "  $PASS : UnboxV29QteDev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/v29qte.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$STUBS"
		(cd "$COPY" && find shared client -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		echo "SOURCES[\"shared/Config/ProductIds.luau\"] = \"return { IsDev = true, IsTest = false, PurchasesDisabled = true }\""
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc v29qte $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $PASS : $c vérification(s), $f échec(s)"
	[ "$c" -gt 0 ] || failed=$((failed + 1))
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

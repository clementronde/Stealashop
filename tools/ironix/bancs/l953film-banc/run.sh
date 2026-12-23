#!/usr/bin/env bash
# Banc l953film (L-953, lot D : film d'ouverture V29 de Clément raccordé au jeu ; Features.UnboxV29 / UnboxV29Dev, tous deux
# à false dans le fichier ; ShelfOpen/CinemaV29Scene, ShelfOpen/V29/Rendu, PartitionArcade et Sons importés tels quels).
# Vrais Rendu, PartitionArcade, Sons, CinemaV29Scene, Config et Shared sur le faux Roblox d'a53 (horloge simulée) ; vraies
# beginV22, finish, releaseOpener, takeCamera et giveCamera de RevealController, extraites et jouées avec des faux autour.
# Passes :
#   identique  les trois fichiers de Clément dans src = ceux de tools/clement/ouverture-v29-f27/V29 (fins de ligne LF),
#              empreinte SHA-256 de Rendu.luau = celle de Branchement.md ; interrupteurs du fichier à false ;
#   on         copie de src, UnboxV29Dev = true, jeu DEV : result construit depuis un RevealStarted (Index trié, gagnant une
#              fois, cote du serveur, ScaleAt(Weight) = taille portée), films de 500 kg et 10 000 kg joués jusqu'au bout
#              (repères sonores, durée, textes), session fermée sur fin, arrêt, mort, départ et nouvelle ouverture (caméra
#              et HUD rendus), ressource manquante → v22b ;
#   off        src tel quel (UnboxV29Dev = false), jeu DEV : V29 jamais consulté, la v22b comme avant ;
#   prod       copie de la passe on, jeu hors DEV : éteint.
#   tutocoupe  copie de la passe on, UnboxV29TutorialDev = false (modèle coupe.sh) : le tuto garde son ancienne ouverture.
# L-953 suite (Cantin 17/12 tard, UnboxV29Tutorial / UnboxV29TutorialDev) : le film V29 aussi dans le tuto (section F de
# tests.luau : vraie tutorialFilmOn de RevealController, objet du tuto (Items.TutorialItemId) joué jusqu'au bout,
# défilement direct gardé si le film est impossible ; camions, crochetage, spectateurs inchangés).
# L-953 suite (Cantin 17/12 tard) : V29 aussi sans magasin (caisse exclusive, colis offerts : faux Reveal/Everywhere),
# exceptions gardées ; le modèle du gagnant fourni au film et montré par lui porte l'effet de mutation tiré (tag RevealItem,
# attribut MutationEffect : ce que MutationFxController habille, banc a225), aucun sans mutation d'effet.
# Attentes en littéraux (durées et nombres de repères : tableau de Branchement.md ; échelles ×12 et ×160 : ses prises).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-identique on off prod tutocoupe}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc l953film (film d'ouverture V29 raccordé, UnboxV29)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
STUBS="$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
V29="$ROOT/tools/clement/ouverture-v29-f27/V29"
GAME="$SRC/client/Controllers/ShelfOpen/V29"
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
for PASS in $PASSES; do
	if [ "$PASS" = "identique" ]; then
		# L-953 suite QTE (Clément 17/12 : « remplacer ensemble Rendu et PartitionArcade ») : le film du lot D est gardé dans
		# V29Avant (UnboxV29Qte coupé) ; V29 porte le candidat V29-QTE (ses empreintes : v29qte-banc) ; Sons reste dans V29.
		# Copie d'avant : run.sh.avant-v29qte.
		AVANT="$SRC/client/Controllers/ShelfOpen/V29Avant"
		for f in Rendu PartitionArcade; do
			if [ -f "$AVANT/$f.luau" ] && [ -f "$V29/$f.luau" ] && [ "$(sha "$AVANT/$f.luau")" = "$(sha "$V29/$f.luau")" ]; then ok "V29Avant/$f.luau du jeu identique à celui de Clément (lot D)"; else ko "V29Avant/$f.luau du jeu identique à celui de Clément (lot D)"; fi
		done
		if [ -f "$GAME/Sons.luau" ] && [ -f "$V29/Sons.luau" ] && [ "$(sha "$GAME/Sons.luau")" = "$(sha "$V29/Sons.luau")" ]; then ok "Sons.luau du jeu identique à celui de Clément"; else ko "Sons.luau du jeu identique à celui de Clément"; fi
		if [ -f "$AVANT/Rendu.luau" ] && [ "$(sha "$AVANT/Rendu.luau")" = "629d347011e92dc06233d595a0b3a6dd2df8bd725bc7ae57446403692c633d45" ]; then ok "V29Avant/Rendu.luau : empreinte de Branchement.md"; else ko "V29Avant/Rendu.luau : empreinte de Branchement.md (629d3470…)"; fi
		n=$(find "$GAME" -type f | wc -l); m=$(find "$AVANT" -type f 2>/dev/null | wc -l)
		if [ "$n" = "6" ] && [ -f "$GAME/.luaurc" ] && [ -f "$GAME/Audio61.luau" ] && [ "$m" = "3" ] && [ -f "$AVANT/.luaurc" ]; then ok "dossiers V29 (candidat, Sons, CadranPC, Audio61, .luaurc) et V29Avant (Rendu, PartitionArcade, .luaurc), ni Demo, ni Donnees, ni Tests"; else ko "dossiers V29 et V29Avant : 6 et 3 fichiers attendus ($n et $m)"; fi
		F="$SRC/shared/Config/Features.luau"
		# 22/12 : X à true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) ; les passes remettent X à false dans leur copie.
		if grep -qE "^	UnboxV29 = true," "$F" && grep -qE "^	UnboxV29Dev = true," "$F"; then ok "Config/Features : UnboxV29 = true et UnboxV29Dev = true (PROD = DEV, Cantin 17/12)"; else ko "Config/Features : UnboxV29 = true et UnboxV29Dev = true (PROD = DEV, Cantin 17/12)"; fi
		if tr -d '\r' < "$F" | grep -qE "^	UnboxV29 = true," && tr -d '\r' < "$F" | grep -qE "^	UnboxV29Dev = true,"; then ok "Config/Features : UnboxV29 et UnboxV29Dev à true (17/12 : la place en fin de table n'est plus exigée, d'autres blocs suivent)"; else ko "Config/Features : UnboxV29 / UnboxV29Dev absents ou éteints"; fi
		if tr -d '\r' < "$F" | grep -qE "^	UnboxV29Tutorial = true," && tr -d '\r' < "$F" | grep -qE "^	UnboxV29TutorialDev = true,"; then ok "Config/Features : UnboxV29Tutorial = true et UnboxV29TutorialDev = true (L-953 suite, film V29 dans le tuto)"; else ko "Config/Features : UnboxV29Tutorial / UnboxV29TutorialDev absents ou mal réglés"; fi
		echo "  identique : $total vérification(s), $failed échec(s)"
		continue
	fi
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY/client/Controllers"
	cp -r "$SRC/shared" "$COPY/shared"
	cp -r "$SRC/client/Controllers/ShelfOpen" "$COPY/client/Controllers/ShelfOpen"
	cp "$SRC/client/Controllers/RevealController.luau" "$COPY/client/Controllers/"
	CF="$COPY/shared/Config/Features.luau"
	# X à false (PROD = DEV depuis, Cantin 17/12) : « prod » reste la passe coupée hors DEV. UnboxV29Everywhere (Cantin 18/12 : film
	# posé devant l'ouvreur sans côté dégagé) coupé partout : ce banc tient le comportement d'avant.
	perl -pi -e 's/^(\t)(UnboxV29|UnboxV29Tutorial|UnboxV29Everywhere|UnboxV29EverywhereDev) = true,/${1}${2} = false,/' "$CF"
	if [ "$(grep -cE "^	(UnboxV29|UnboxV29Tutorial|UnboxV29Everywhere|UnboxV29EverywhereDev) = false," "$CF")" != "4" ]; then echo "  $PASS : UnboxV29 et les suivants pas coupés dans la copie"; failed=$((failed + 1)); continue; fi
	if [ "$PASS" != "off" ]; then
		perl -pi -e 's/^(\t)UnboxV29Dev = false,/${1}UnboxV29Dev = true,/' "$CF"
		if ! grep -qE "^	UnboxV29Dev = true," "$CF"; then echo "  $PASS : UnboxV29Dev pas allumé dans la copie"; failed=$((failed + 1)); continue; fi
	else
		# Cantin 17/12 tard : UnboxV29Dev est à true dans le fichier ; la passe « off » le coupe dans sa copie (modèle coupe.sh).
		perl -pi -e 's/^(\t)UnboxV29Dev = true,.*$/${1}UnboxV29Dev = false,/' "$CF"
		if ! grep -qE "^	UnboxV29Dev = false," "$CF"; then echo "  $PASS : UnboxV29Dev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	fi
	if [ "$PASS" = "tutocoupe" ]; then
		# L-953 suite : film V29 allumé, celui du tuto coupé dans la copie (modèle coupe.sh).
		perl -pi -e 's/^(\t)UnboxV29TutorialDev = true,.*$/${1}UnboxV29TutorialDev = false,/' "$CF"
		if ! grep -qE "^	UnboxV29TutorialDev = false," "$CF"; then echo "  $PASS : UnboxV29TutorialDev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	fi
	IS_DEV=true; [ "$PASS" = "prod" ] && IS_DEV=false
	OUT="$TMP/l953film.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$STUBS"
		(cd "$COPY" && find shared client -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		echo "SOURCES[\"shared/Config/ProductIds.luau\"] = \"return { IsDev = $IS_DEV, IsTest = false, PurchasesDisabled = true }\""
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc l953film $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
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

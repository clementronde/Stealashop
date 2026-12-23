#!/usr/bin/env bash
# Banc v29selection (L-953 V29-Selection, Clément 18/12 : tools/clement/ouverture-v29-f27/V29-Selection/Raccord.md ;
# Features.UnboxV29Selection / UnboxV29SelectionDev, lus avec UnboxV29 et UnboxV29Qte ; et Cantin 18/12, « le film V29 sur
# toutes les ouvertures sauf camions, fourgon et Fortune Vault » : Features.UnboxV29Everywhere / UnboxV29EverywhereDev).
# Vrais ShelfOpen/V29 (Rendu et PartitionArcade du candidat, CadranPC et Sons gardés), V29Qte (le V29-QTE d'avant),
# V29Avant, CinemaV29Scene, Config et Shared sur le faux Roblox d'a53 ; vraies takeCamera, giveCamera, releaseOpener,
# stopV29, finish, handOverPick, beginV22, beginV29Pick et shelfOfPrompt de RevealController, extraites et jouées avec des
# faux autour. Passes :
#   identique   V29/Rendu = celui de V29-Camera (L-1009, Clément 23/12 : la caméra recule devant une grande caisse, seule
#               différence avec V29-Selection), PartitionArcade = celle de V29-Selection, V29Qte/Rendu et PartitionArcade = ceux de V29-QTE,
#               CadranPC et Sons gardés (fins de ligne LF) ; interrupteurs du fichier ;
#   on          src tel quel, jeu DEV : clone préparé à l'invite (un seul ticket, passé une fois, renouvelé, fermé au
#               changement de cible) ; crochetage : départ sur le vrai colis du rayon, une seule chute, caisse au sol
#               pendant le crochetage ; film après crochetage (0 réussite) : Grounded, aucune nouvelle chute ; chute
#               directe sans crochetage (tuto) ; couvercle à 0,414 s ; durée = Rendu.timeline ; caisse exclusive au
#               film (Index de la caisse) ; inventaire des ouvertures (chaque entrée au film V29, camions, fourgon et
#               Fortune Vault sans RevealStarted) ;
#   off         copie de src, UnboxV29Selection(Dev) = false : le V29-QTE d'avant (V29Qte), aucun ticket ;
#   offpartout  copie de src, UnboxV29Everywhere(Dev) = false : caisse exclusive hors du film, comme avant ;
#   mutant      copie de src où le film après crochetage ne reçoit plus Grounded : le banc doit le voir (rouge attendu).
# Attentes en littéraux (Raccord.md : contact à 0,54 s, fin de l'amortissement à 0,634 s, chute directe 0,32 s, couvercle
# 0,414 s ; tableau des durées de V29-QTE ; cotes de la caisse 30/30/25/10/4/1 % calculées à la main).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-identique on off offpartout mutant}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc v29selection (candidat V29-Selection raccordé, UnboxV29Selection ; UnboxV29Everywhere)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
STUBS="$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
SEL="$ROOT/tools/clement/ouverture-v29-f27/V29-Selection"
CAM="$ROOT/tools/clement/ouverture-v29-f27/V29-Camera"
QTE="$ROOT/tools/clement/ouverture-v29-f27/V29-QTE"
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
		for f in Rendu PartitionArcade; do
			from="$SEL"; [ "$f" = "Rendu" ] && from="$CAM"
			if same "$GAME/V29/$f.luau" "$from/$f.luau"; then ok "V29/$f.luau du jeu identique à celui de $(basename "$from")"; else ko "V29/$f.luau du jeu identique à celui de $(basename "$from")"; fi
			if same "$GAME/V29Qte/$f.luau" "$QTE/$f.luau"; then ok "V29Qte/$f.luau (coupé) identique à celui de V29-QTE"; else ko "V29Qte/$f.luau (coupé) identique à celui de V29-QTE"; fi
		done
		for f in CadranPC Sons; do
			if same "$GAME/V29/$f.luau" "$QTE/$f.luau"; then ok "V29/$f.luau gardé (celui de V29-QTE)"; else ko "V29/$f.luau gardé (celui de V29-QTE)"; fi
		done
		# L-1009 (23/12) : empreinte annoncée par Clément, et rien d'autre de changé depuis V29-Selection : 2 lignes remplacées,
		# 6 ajoutées, toutes sur le recul de la caméra.
		if [ "$(sha "$GAME/V29/Rendu.luau")" = "255ed4a94b19deec91370bcc09a0edb447e43019934ef7c3bcd74433fed4a491" ]; then ok "V29/Rendu.luau : empreinte annoncée (L-1009)"; else ko "V29/Rendu.luau : empreinte annoncée (L-1009)"; fi
		diff <(tr -d '\r' < "$SEL/Rendu.luau") <(tr -d '\r' < "$GAME/V29/Rendu.luau") > "$TMP/recul.diff"
		moved="$(grep -c '^<' "$TMP/recul.diff") $(grep -c '^>' "$TMP/recul.diff") $(grep '^>' "$TMP/recul.diff" | grep -c 'recul')"
		if [ "$moved" = "2 8 8" ]; then ok "V29/Rendu.luau : seul le recul change depuis V29-Selection"; else ko "V29/Rendu.luau : seul le recul change depuis V29-Selection ($moved)"; fi
		if [ "$(sha "$SEL/Rendu.luau")" != "$(sha "$QTE/Rendu.luau")" ]; then ok "V29-Selection/Rendu diffère de celui de V29-QTE (vrai nouveau candidat)"; else ko "V29-Selection/Rendu diffère de celui de V29-QTE"; fi
		n=$(find "$GAME/V29" -type f | wc -l)
		if [ "$n" = "6" ] && [ -f "$GAME/V29/.luaurc" ] && [ -f "$GAME/V29/Audio61.luau" ]; then ok "dossier V29 : Rendu, PartitionArcade, CadranPC, Sons, Audio61 (L-953 Audio61) et .luaurc seulement"; else ko "dossier V29 : six fichiers attendus, Audio61 compris ($n)"; fi
		n=$(find "$GAME/V29Qte" -type f | wc -l)
		if [ "$n" = "3" ] && [ -f "$GAME/V29Qte/.luaurc" ]; then ok "dossier V29Qte : Rendu, PartitionArcade et .luaurc seulement"; else ko "dossier V29Qte : trois fichiers attendus ($n)"; fi
		F="$SRC/shared/Config/Features.luau"
		for name in UnboxV29Selection UnboxV29SelectionDev UnboxV29Everywhere UnboxV29EverywhereDev; do
			if tr -d '\r' < "$F" | grep -qE "^	$name = true,"; then ok "Config/Features : $name = true (plus de différence DEV / PROD)"; else ko "Config/Features : $name = true"; fi
		done
		echo "  identique : $((total)) vérification(s), $((failed - before)) échec(s)"
		continue
	fi
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY/client/Controllers" "$COPY/server/Services"
	cp -r "$SRC/shared" "$COPY/shared"
	cp -r "$SRC/client/Controllers/ShelfOpen" "$COPY/client/Controllers/ShelfOpen"
	cp "$SRC/client/Controllers/RevealController.luau" "$COPY/client/Controllers/"
	CF="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)UnboxV29Selection(Dev)? = true,/${1}UnboxV29Selection${2} = false,/' "$CF"
		if ! tr -d '\r' < "$CF" | grep -qE "^	UnboxV29SelectionDev = false,"; then echo "  $PASS : UnboxV29SelectionDev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	elif [ "$PASS" = "offpartout" ]; then
		perl -pi -e 's/^(\t)UnboxV29Everywhere(Dev)? = true,/${1}UnboxV29Everywhere${2} = false,/' "$CF"
		if ! tr -d '\r' < "$CF" | grep -qE "^	UnboxV29EverywhereDev = false,"; then echo "  $PASS : UnboxV29EverywhereDev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	elif [ "$PASS" = "mutant" ]; then
		M="$COPY/client/Controllers/ShelfOpen/CinemaV29Scene.luau"
		perl -pi -e 's/^(\t\t)fields\.Grounded = handed/${1}fields.Grounded = false/' "$M"
		if ! tr -d '\r' < "$M" | grep -qE "^		fields\.Grounded = false"; then echo "  $PASS : mutant pas posé dans la copie"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/v29selection.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$STUBS"
		echo "SERVER = {}"
		(cd "$COPY" && find shared client -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		# Inventaire : sources serveur lues comme du texte (jamais exécutées).
		for f in MonetizationService StoreHeistService RewardService WheelService ArmoredVanService FortuneTowerService TruckEventService; do
			printf 'SERVER["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/server/Services/$f.luau"; printf '\n]==========]\n'
		done
		echo "SOURCES[\"shared/Config/ProductIds.luau\"] = \"return { IsDev = true, IsTest = false, PurchasesDisabled = true, Pick = function(_, id) return id end }\""
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; elif [ "$PASS" != "mutant" ]; then printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc v29selection $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	if [ "$PASS" = "mutant" ]; then
		# Le mutant doit tomber sur la vérification ciblée (film après crochetage : aucune nouvelle chute).
		if printf '%s\n' "$out" | grep -q "ÉCHEC.*\[cible du mutant\]"; then ok "mutant (Grounded retiré) vu par le banc ($f échec(s))"; echo "  mutant : rouge comme attendu ($f échec(s) sur $c)"; else ko "mutant (Grounded retiré) non vu par le banc"; fi
		continue
	fi
	echo "  $PASS : $c vérification(s), $f échec(s)"
	[ "$c" -gt 0 ] || failed=$((failed + 1))
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

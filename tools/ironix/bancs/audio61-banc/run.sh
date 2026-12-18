#!/usr/bin/env bash
# Banc audio61 (L-953 Audio61, Clément 18/12 : tools/clement/ouverture-v29-f27/V29-Audio61/Raccord.md ; Features.UnboxAudio61
# = false / UnboxAudio61Dev = true, DEV seulement). Vrais ShelfOpen/V29 (Rendu, PartitionArcade, Sons, Audio61 de Clément),
# V29Avant, CinemaV29Scene, Config et Shared sur le faux Roblox d'a53 ; configuration privée remplacée par de faux
# identifiants (rbxassetid://9000001 à 9000009 pour I26_1 à I26_9, 9100001 à 9100007 de Common à Secret) ; les vrais ne
# sont jamais dans Git. Passes :
#   identique   V29/Audio61 du jeu = celui de Clément (empreinte LF relevée le 18/12), interrupteurs du fichier, aucun
#               identifiant sonore dans CinemaV29Scene ni dans Audio61 ;
#   on          src tel quel, jeu DEV, configuration posée avant le chargement : préchargement 25 + 16 en une fois ; crans
#               → I26_1, I26_2… (4 crans au rang 1, 5 au dernier rang sous 10 kg, 9 au dernier rang à 500 kg ; Roll3 répété
#               = cran suivant ; cran compté même volume coupé), dernier cran à +1,8 demi-ton, Prize → R de la rareté gagnée,
#               autres repères et crans en trop → kit ; son pas chargé : repli du roulement entier ou de Prize seul ; film
#               hors V29-Selection : kit ;
#   tardif      configuration posée après le chargement : complément de 16 sons seul à l'ouverture suivante, puis routage ;
#   sansconfig, incomplet (Secret absent), horsdev (GameId de la PROD) : sons du kit, sans erreur ;
#   off         copie de src, UnboxAudio61Dev = false : sons du kit, aucun préchargement de la configuration ;
#   mutant      copie de src où onCue rejoue Sons[name] : le banc doit le voir (rouge attendu).
# Attentes en littéraux (Raccord.md : crans I26 par ordre, Prize de Common à Secret, +1,8 demi-ton au dernier cran ;
# gain d'un cran au départ de la progression 0,7 × 0,78 = 0,546).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-identique on tardif sansconfig incomplet horsdev off mutant}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc audio61 (sons Audio61 de Clément dans le film V29-Selection, UnboxAudio61, DEV)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
STUBS="$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
CLEM="$ROOT/tools/clement/ouverture-v29-f27/V29-Audio61"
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

for PASS in $PASSES; do
	if [ "$PASS" = "identique" ]; then
		before=$failed
		if [ -f "$GAME/V29/Audio61.luau" ] && [ "$(sha "$GAME/V29/Audio61.luau")" = "$(sha "$CLEM/Audio61.luau")" ]; then ok "V29/Audio61.luau du jeu identique à celui de Clément"; else ko "V29/Audio61.luau du jeu identique à celui de Clément"; fi
		# Empreinte SHA-256 (fins de ligne LF) relevée sur la remise de Clément le 18/12.
		if [ -f "$GAME/V29/Audio61.luau" ] && [ "$(sha "$GAME/V29/Audio61.luau")" = "3c2ddd000d9b689cf0cecaec58c9af16dd699e13d63171455b86650eef2d4864" ]; then ok "V29/Audio61.luau : empreinte 3c2ddd00… de la remise"; else ko "V29/Audio61.luau : empreinte 3c2ddd00… de la remise"; fi
		F="$SRC/shared/Config/Features.luau"
		if tr -d '\r' < "$F" | grep -qE "^	UnboxAudio61 = false,$"; then ok "Config/Features : UnboxAudio61 = false (DEV seulement, demande de Clément)"; else ko "Config/Features : UnboxAudio61 = false"; fi
		if tr -d '\r' < "$F" | grep -qE "^	UnboxAudio61Dev = true,$"; then ok "Config/Features : UnboxAudio61Dev = true"; else ko "Config/Features : UnboxAudio61Dev = true"; fi
		n=$(grep -c "rbxassetid://[0-9]" "$GAME/CinemaV29Scene.luau" "$GAME/V29/Audio61.luau" | awk -F: '{ s += $2 } END { print s + 0 }')
		if [ "$n" = "0" ]; then ok "aucun identifiant sonore de la configuration privée dans CinemaV29Scene ni Audio61"; else ko "identifiant sonore écrit dans CinemaV29Scene ou Audio61 ($n)"; fi
		echo "  identique : $((total)) vérification(s), $((failed - before)) échec(s)"
		continue
	fi
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY/client/Controllers"
	cp -r "$SRC/shared" "$COPY/shared"
	cp -r "$SRC/client/Controllers/ShelfOpen" "$COPY/client/Controllers/ShelfOpen"
	CF="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)UnboxAudio61(Dev)? = true,/${1}UnboxAudio61${2} = false,/' "$CF"
		if ! tr -d '\r' < "$CF" | grep -qE "^	UnboxAudio61Dev = false,"; then echo "  $PASS : UnboxAudio61Dev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
	elif [ "$PASS" = "mutant" ]; then
		M="$COPY/client/Controllers/ShelfOpen/CinemaV29Scene.luau"
		perl -pi -e 's/^(\t\t)sound\.SoundId = id\r?$/${1}sound.SoundId = Sons[name]/' "$M"
		if ! tr -d '\r' < "$M" | grep -qE "^		sound\.SoundId = Sons\[name\]$"; then echo "  $PASS : mutant pas posé dans la copie"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/audio61.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$STUBS"
		(cd "$COPY" && find shared client -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		echo "SOURCES[\"shared/Config/ProductIds.luau\"] = \"return { IsDev = true, IsTest = false, PurchasesDisabled = true, Pick = function(_, id) return id end }\""
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; elif [ "$PASS" != "mutant" ]; then printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc audio61 $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	if [ "$PASS" = "mutant" ]; then
		if printf '%s\n' "$out" | grep -q "ÉCHEC.*\[cible du mutant\]"; then ok "mutant (onCue rejoue le kit) vu par le banc ($f échec(s))"; echo "  mutant : rouge comme attendu ($f échec(s) sur $c)"; else ko "mutant (onCue rejoue le kit) non vu par le banc"; fi
		continue
	fi
	echo "  $PASS : $c vérification(s), $f échec(s)"
	[ "$c" -gt 0 ] || failed=$((failed + 1))
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

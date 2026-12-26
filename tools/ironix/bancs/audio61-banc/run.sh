#!/usr/bin/env bash
# Banc audio61 (L-953 Audio61 et P29, Clément 18/12 : tools/clement/ouverture-v29-f27/V29-Audio61/Raccord.md ; Features.UnboxAudio61
# et UnboxAudio61Dev = true ; dans tous les jeux depuis le 26/12, L-1057). Vrais ShelfOpen/V29 (Rendu, PartitionArcade, Sons, Audio61 de Clément),
# V29Avant, CinemaV29Scene, Config et Shared sur le faux Roblox d'a53 ; configuration privée remplacée par de faux
# identifiants (rbxassetid://9000001 à 9000009 pour I26_1 à I26_9, 9100001 à 9100007 de Common à Secret, 9200001 pour P29) ;
# les vrais ne sont jamais dans Git. ContentProvider simulé : un son n'est chargé (Success) qu'après son préchargement. Passes :
#   identique   V29/Audio61 du jeu = celui de Clément (empreinte LF de la remise P29), interrupteurs du fichier, aucun
#               identifiant sonore dans CinemaV29Scene ni dans Audio61 ;
#   on          src tel quel, jeu DEV, configuration posée avant le chargement : 25 sons du kit puis les 17 de la
#               configuration (P29 compris) préchargés au chargement, Sound muets gardés sous SoundService ; crans → I26_1,
#               I26_2… (4 au rang 1, 5 au dernier rang sous 10 kg, 9 à 500 kg ; Roll3 répété = cran suivant ; cran compté
#               volume coupé), dernier cran à +1,8 demi-ton, Prize → R de la rareté gagnée ; chargement relu au premier cran
#               et à Prize ; son pas chargé : repli du roulement entier ou de Prize seul ; film hors V29-Selection : kit ;
#               P29 une fois à 0,32 s (chute directe) et à 0,54 s (crochetage), rien après un crochetage, silence s'il n'est
#               pas chargé ou volume coupé ;
#   tardif      configuration posée après le chargement : ses 17 sons préchargés à son arrivée, sans attendre une ouverture ;
#               première ouverture à froid à 5 crans : I26 jusqu'au bout ;
#   incomplet   (Secret absent) : sons du kit, P29 quand même ;
#   prod        GameId de la PROD : comme « on » (L-1057) ;
#   sansconfig  sons du kit, aucun P29, sans erreur ;
#   revele      (L-1057) Sound Unbox_Reveal dans Assets/Sounds : joué à Prize avec son volume, sa vitesse et son départ, un demi-ton
#               de plus par rareté ; les crans ne changent pas ; pas chargé ou MomentSounds coupé : R de la rareté ;
#   bloque      préchargement de la configuration qui ne rend jamais la main : film préparé et lancé, un son du kit par
#               repère (ni doublon ni silence), onCue sans attente, P29 muet ;
#   off         copie de src, UnboxAudio61Dev = false : comme sansconfig ;
#   mutant      copie de src où les voix rejouent Sons[name] : le banc doit le voir (rouge attendu) ;
#   mutrevele   copie de src où la rareté ne monte plus le son de la révélation : rouge attendu.
# Attentes en littéraux (Raccord.md : crans I26 par ordre, Prize de Common à Secret, +1,8 demi-ton au dernier cran, contact
# à 0,32 s et 0,54 s ; gain d'un cran au départ de la progression 0,7 × 0,78 = 0,546).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-identique on prod tardif sansconfig incomplet revele bloque off mutant mutrevele}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc audio61 (sons Audio61 de Clément dans le film V29-Selection, UnboxAudio61)"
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
		if [ -f "$GAME/V29/Audio61.luau" ] && [ "$(sha "$GAME/V29/Audio61.luau")" = "6b0f1bf3d3c6e6a9e405c0c5d4cc064870838b27de051ae7a63a9db397c99145" ]; then ok "V29/Audio61.luau : empreinte 6b0f1bf3… de la remise P29"; else ko "V29/Audio61.luau : empreinte 6b0f1bf3… de la remise P29"; fi
		F="$SRC/shared/Config/Features.luau"
		if tr -d '\r' < "$F" | grep -qE "^	UnboxAudio61 = true,$"; then ok "Config/Features : UnboxAudio61 = true (L-1057)"; else ko "Config/Features : UnboxAudio61 = true"; fi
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
	if [ "$PASS" = "mutrevele" ]; then
		M="$COPY/client/Controllers/ShelfOpen/CinemaV29Scene.luau"; cp "$M" "$TMP/avant"
		perl -pi -e 's/ \* UnboxConfig\.RevealSound\.Step \^ steps//' "$M"
		if cmp -s "$M" "$TMP/avant"; then echo "  $PASS : mutant pas posé dans la copie"; failed=$((failed + 1)); continue; fi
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; elif [ "${PASS#mut}" = "$PASS" ]; then printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc audio61 $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	if [ "${PASS#mut}" != "$PASS" ]; then
		if printf '%s\n' "$out" | grep -q "ÉCHEC.*\[cible du mutant\]"; then ok "$PASS vu par le banc ($f échec(s))"; echo "  $PASS : rouge comme attendu ($f échec(s) sur $c)"; else ko "$PASS non vu par le banc"; fi
		continue
	fi
	echo "  $PASS : $c vérification(s), $f échec(s)"
	[ "$c" -gt 0 ] || failed=$((failed + 1))
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

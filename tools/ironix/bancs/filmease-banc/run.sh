#!/usr/bin/env bash
# Banc filmease (Cantin 18/12, retour de Clément sur le film V29 : ease in / ease out et murs entre la caméra et l'objet ;
# Features.FilmEaseWalls / FilmEaseWallsDev, ShelfOpen/FilmEaseWalls). Vrais ShelfOpen/CinemaV29Scene, FilmEaseWalls, V29
# (Rendu, PartitionArcade, Sons de Clément), V29Avant, Reveal/HideShelves, UI/LocalHide, Config et Shared sur le faux
# Roblox d'a53 ; vraie v22Land de RevealController extraite. Passes :
#   on        src tel quel (jeu DEV) : courbe Sine InOut de 0,35 s, fondu d'entrée du film et du crochetage V29, aucun après
#             un crochetage, durée, instants des sons et révélation inchangés ; retour en fondu (dernier plan gardé, caméra
#             du jeu rendue à elle-même avant qu'elle calcule, mélange, fin à 0,35 s) ; v22Land ne repose plus la caméra
#             d'avant pendant le retour ; murs (CanQuery coupé ou non, dans le magasin ou hors de lui) cachés entre la
#             caméra et le colis, décalques compris, remis à l'identique en fin, en annulation, sur nouvelle ouverture et
#             quand une autre caméra scriptée prend la main ; joueur, PNJ, objet, colis, débris de la casse, sol, pièce déjà
#             cachée ailleurs et meubles de HideShelves jamais pris ; au plus 18 rayons par image ;
#   off       copie, FilmEaseWalls et FilmEaseWallsDev = false : coupes sèches, aucun mur caché, aucun rayon ;
#   mutant-ease   copie, courbe linéaire (attendu : rouge) ;
#   mutant-garde  copie, PNJ et persos non protégés (attendu : rouge) ;
#   mutant-zone   copie, test de segment sur le magasin seul, comme avant le 18/12 (attendu : rouge, section J).
# Section J (vidéo de Cantin du 18/12) : géométrie réelle du fond de STORE_Z6_Sparte et des collines de Zone_6
# (sparte-z6.luau, relevée dans la place DEV), film de 1 040 kg au pied du présentoir 8.
# Section K (L-1031, 23/12) : zone 6 Grèce v3 (grece-v3-z6.luau, relevée dans la place DEV), quatre présentoirs des deux magasins.
# Attentes en littéraux (0,35 s ; Sine InOut : 0,5 à mi-course, 0,1464466 au quart ; durée 4,00 s et révélation 2,64 s
# du film de 1,6 kg, Raccord.md de V29-QTE).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off mutant-ease mutant-garde mutant-zone}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc filmease (film V29 : fondus et murs, FilmEaseWalls)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
STUBS="$NOTES/a150-banc/autres-bancs/a53-banc/stubs.luau"
total=0; failed=0
if [ ! -f "$STUBS" ]; then
	echo "ÉCHEC : faux Roblox d'a53 absent ($STUBS)"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
for PASS in $PASSES; do
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; mkdir -p "$COPY/client/Controllers/Reveal" "$COPY/client/Controllers/UI"
	cp -r "$SRC/shared" "$COPY/shared"
	cp -r "$SRC/client/Controllers/ShelfOpen" "$COPY/client/Controllers/ShelfOpen"
	cp "$SRC/client/Controllers/Reveal/HideShelves.luau" "$COPY/client/Controllers/Reveal/"
	cp "$SRC/client/Controllers/UI/LocalHide.luau" "$COPY/client/Controllers/UI/"
	cp "$SRC/client/Controllers/RevealController.luau" "$COPY/client/Controllers/"
	CF="$COPY/shared/Config/Features.luau"
	FE="$COPY/client/Controllers/ShelfOpen/FilmEaseWalls.luau"
	case "$PASS" in
		off)
			perl -pi -e 's/^(\t)FilmEaseWalls(Dev)? = true,/${1}FilmEaseWalls${2} = false,/' "$CF"
			if ! tr -d '\r' < "$CF" | grep -qE "^	FilmEaseWallsDev = false,"; then echo "  $PASS : FilmEaseWallsDev pas coupé dans la copie"; failed=$((failed + 1)); continue; fi
			;;
		mutant-ease)
			perl -pi -e 's/return 0\.5 - 0\.5 \* math\.cos\(math\.pi \* x\)/return x/' "$FE"
			if tr -d '\r' < "$FE" | grep -q "math.cos(math.pi \* x)"; then echo "  $PASS : mutant pas posé"; failed=$((failed + 1)); continue; fi
			;;
		mutant-zone)
			perl -pi -e 's/for _, d in areaOf\(store\):GetDescendants\(\) do/for _, d in store:GetDescendants() do/' "$FE"
			if tr -d '\r' < "$FE" | grep -q "areaOf(store):GetDescendants()"; then echo "  $PASS : mutant pas posé"; failed=$((failed + 1)); continue; fi
			;;
		mutant-garde)
			perl -0pi -e 's/if at:IsA\("Model"\) and at:FindFirstChildOfClass\("Humanoid"\) ~= nil then\r?\n\t\t\treturn true/if false then\r\n\t\t\treturn true/' "$FE"
			if tr -d '\r' < "$FE" | grep -q 'if at:IsA("Model") and at:FindFirstChildOfClass("Humanoid") ~= nil then'; then echo "  $PASS : mutant pas posé"; failed=$((failed + 1)); continue; fi
			;;
	esac
	OUT="$TMP/filmease.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$STUBS"
		(cd "$COPY" && find shared client -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
		done
		echo "SOURCES[\"shared/Config/ProductIds.luau\"] = \"return { IsDev = true, IsTest = false, PurchasesDisabled = true }\""
		tr -d '\r' < "$H/sparte-z6.luau"
		tr -d '\r' < "$H/grece-v3-z6.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc filmease $PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	case "$PASS" in
		mutant-*)
			[ "${VERBOSE:-}" = "1" ] && printf '%s\n' "$out"
			if [ -z "$line" ]; then
				printf '%s\n' "$out" | tail -8 | sed "s/^/[$PASS] /"
				echo "  $PASS : arrêté avant la fin (un mutant doit rougir sur une assertion, pas planter)"
				total=$((total + 1)); failed=$((failed + 1)); continue
			fi
			f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
			printf '%s\n' "$out" | grep -E "ÉCHEC" | head -4 | sed "s/^/[$PASS, attendu] /"
			total=$((total + 1))
			if [ "$f" -gt 0 ]; then echo "  $PASS : rouge comme attendu ($f échec(s))"; else echo "  $PASS : ÉCHEC, le mutant passe au vert"; failed=$((failed + 1)); fi
			continue
			;;
	esac
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | sed "s/^/[$PASS] /" | head -40 || true; fi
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

#!/usr/bin/env bash
# Banc cassecolis (L-953, casse F27 ; Cantin 18/12 : « les trucs qu'il ne faut pas qui se cassent, c'est tout ce qui est colis
# dans le magasin, et le truc sur lequel est posé le colis, la petite étagère » ; Features.SmashKeepShelves /
# SmashKeepShelvesDev ; Shared/StoreSmash/Shelves, raccord de Contacts au serveur et au client).
#   on       copie de src (SmashKeepShelves = true, film V29 coupé comme la passe « on » de l953casse) : tests.luau ;
#   off      copie de src, SmashKeepShelves et SmashKeepShelvesDev à false : comme avant (tout casse) ;
#   mutants  copie « on » avec Shelves retouché (pièces gardées laissées dans l'index ; rayon de garde nul) : le banc
#            doit rougir sur chacune (sinon il ne prouve rien).
# Entrée du lanceur :  "cassecolis:$REPO/tools/ironix/bancs/cassecolis-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
total=0
failed=0
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT

# Prépare la copie de src d'une passe ; rend 1 si un interrupteur attendu manque.
prepare() {
	local pass="$1" COPY="$TMP/src-$1"
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"
	rm -f "$COPY/shared/StoreSmash/SurfacesZ4.luau"
	local F="$COPY/shared/Config/Features.luau"
	perl -pi -e 's/^(\t)UnboxV29(Dev)? = true,.*$/${1}UnboxV29$2 = false,/' "$F"
	[ "$(grep -cE "^	UnboxV29(Dev)? = false," "$F")" = "2" ] || { echo "  $pass : UnboxV29 introuvable : 0 vérification(s), 1 échec(s)"; return 1; }
	grep -q "^	StoreSmash = true," "$F" || { echo "  $pass : Features.StoreSmash n'est pas à true dans src : 0 vérification(s), 1 échec(s)"; return 1; }
	if [ "$pass" = "off" ]; then
		perl -pi -e 's/^(\t)SmashKeepShelves(Dev)? = true,.*$/${1}SmashKeepShelves$2 = false,/' "$F"
		[ "$(grep -cE "^	SmashKeepShelves(Dev)? = false," "$F")" = "2" ] || { echo "  off : SmashKeepShelves introuvable : 0 vérification(s), 1 échec(s)"; return 1; }
	else
		[ "$(grep -cE "^	SmashKeepShelves(Dev)? = true," "$F")" = "2" ] || { echo "  $pass : SmashKeepShelves et SmashKeepShelvesDev ne sont pas à true dans src : 0 vérification(s), 1 échec(s)"; return 1; }
	fi
	local S="$COPY/shared/StoreSmash/Shelves.luau"
	case "$pass" in
		mutant-index)
			perl -0pi -e 's/\t\tindexed\[p\] = nil\r?\n//' "$S"
			grep -q "indexed\[p\] = nil" "$S" && { echo "  $pass : mutation impossible : 0 vérification(s), 1 échec(s)"; return 1; } ;;
		mutant-rayon)
			perl -pi -e 's/^(\t)KeepRadius = 4,/${1}KeepRadius = 0,/' "$COPY/shared/Config/StoreSmash.luau"
			grep -q "KeepRadius = 0," "$COPY/shared/Config/StoreSmash.luau" || { echo "  $pass : mutation impossible : 0 vérification(s), 1 échec(s)"; return 1; } ;;
	esac
	return 0
}

run_pass() {
	local pass="$1" mode="$2" COPY="$TMP/src-$1" OUT="$TMP/cassecolis-$1.luau"
	{
		printf -- '--!nocheck\nSMASH_PASS = "%s"\n' "$mode"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$B53/stubs.luau"
		(cd "$COPY" && find shared client/Controllers/StoreSmash client/Controllers/ShelfOpen/V29 client/Controllers/StoreSmashController.luau server/Services/StoreSmashService.luau -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$COPY/$f"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	"$LUAU" "$(cygpath -w "$OUT")" 2>&1
}

for pass in ${PASSES:-on off mutant-index mutant-rayon}; do
	if ! prepare "$pass"; then failed=$((failed + 1)); continue; fi
	mode="$pass"; [ "${pass#mutant}" != "$pass" ] && mode="on"
	out=$(run_pass "$pass" "$mode")
	line=$(printf '%s\n' "$out" | grep -E "^banc cassecolis $mode : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ "${pass#mutant}" != "$pass" ]; then
		[ "${VERBOSE:-}" = "1" ] && printf '%s\n' "$out"
		fails=$(printf '%s' "$line" | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
		checks=$(printf '%s' "$line" | sed -nE 's/.* ([0-9]+) vérification.*/\1/p')
		total=$((total + 1))
		if [ -n "$fails" ] && [ "$fails" -gt 0 ] && [ "${checks:-0}" -gt 0 ]; then
			echo "  $pass : rouge comme attendu ($fails assertion(s) fausse(s) sur $checks) : 1 vérification(s), 0 échec(s)"
			printf '%s\n' "$out" | grep -E "ÉCHEC" | head -3 | sed -E 's/^ *ÉCHEC/      rougit sur :/'
		else
			echo "  $pass : ÉCHEC, le mutant passe ou le banc s'arrête (lu « ${line:-rien} ») : 1 vérification(s), 1 échec(s)"
			failed=$((failed + 1))
		fi
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error|attempt" | head -30 || true; fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		line="banc cassecolis $pass : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	fi
	echo "  $line"
	total=$((total + $(printf '%s' "$line" | sed -E 's/.*: ([0-9]+) vérif.*/\1/;s/.*arrêté.*/0/')))
	failed=$((failed + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
done
echo "banc cassecolis : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
